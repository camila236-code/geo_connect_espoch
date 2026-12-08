import json
import os
import ezdxf
from pyproj import Transformer
from shapely.geometry import LineString, MultiPolygon, Point, Polygon, mapping
from shapely.ops import polygonize, transform, unary_union

DXF_PATH = r"C:\Users\PC\Downloads\fichas fie.dxf"
OUT_DIR = os.path.join(os.path.dirname(__file__), "out")
os.makedirs(OUT_DIR, exist_ok=True)

transformer = Transformer.from_crs("EPSG:32717", "EPSG:4326", always_xy=True)


def to_wgs84(geom):
    return transform(lambda x, y: transformer.transform(x, y), geom)


def main():
    print("Loading DXF...")
    doc = ezdxf.readfile(DXF_PATH)
    msp = doc.modelspace()

    # 1. Collect building labels (IDENTIFICACION IMR and faculty name layers N *)
    imr_labels = []
    name_labels = []
    for e in msp.query("TEXT MTEXT"):
        lay = e.dxf.layer
        txt = e.plain_text() if e.dxftype() == "MTEXT" else e.dxf.text
        txt = " ".join(txt.split()).strip()
        if not txt:
            continue
        pt = Point(e.dxf.insert.x, e.dxf.insert.y)
        if lay == "IDENTIFICACION IMR":
            imr_labels.append((pt, txt))
        elif lay == "N FIE" or (lay.startswith("N ") and len(txt) > 2):
            name_labels.append((pt, lay, txt))

    print(f"Labels: {len(imr_labels)} IMR, {len(name_labels)} N-*")

    # 2. Extract closed polylines and linework from EDIFICIOS & AE - Construcciones
    polys = []
    lines = []
    target_layers = {"EDIFICIOS", "AE - Construcciones"}
    for e in msp:
        if e.dxf.layer not in target_layers:
            continue
        t = e.dxftype()
        if t == "LWPOLYLINE":
            pts = list(e.get_points("xy"))
            if len(pts) >= 3 and e.closed:
                p = Polygon(pts)
                if not p.is_valid:
                    p = p.buffer(0)
                if p.is_valid and p.area >= 15.0:
                    polys.append(p)
            elif len(pts) >= 2:
                for i in range(len(pts) - 1):
                    lines.append(LineString([pts[i], pts[i + 1]]))
        elif t == "LINE":
            s = (e.dxf.start.x, e.dxf.start.y)
            end = (e.dxf.end.x, e.dxf.end.y)
            if s != end:
                lines.append(LineString([s, end]))

    print(f"Raw closed LWPOLYLINEs (>=15m2): {len(polys)}, LINE segments: {len(lines)}")

    # Polygonize linework into closed building footprints
    poly_from_lines = [p for p in polygonize(lines) if p.area >= 15.0]
    print(f"Polygonized from LINEs (>=15m2): {len(poly_from_lines)}")

    # Merge overlapping/adjacent footprints lightly? No, keep distinct footprints,
    # deduplicate nearly identical polygons by centroid+area or union touching parts?
    # Using unary_union with a tiny snap or keeping separate footprints:
    # Let's combine and filter out interior courtyard holes / tiny slivers (< 20 m2)
    all_raw = polys + poly_from_lines
    merged = unary_union(all_raw)
    geoms = list(merged.geoms) if isinstance(merged, MultiPolygon) else [merged]
    footprints = [g.simplify(0.15, preserve_topology=True) for g in geoms if g.area >= 20.0]
    print(f"Final deduplicated building footprints (>=20m2): {len(footprints)}")

    features = []
    fie_count = 0
    for idx, poly in enumerate(footprints, start=1):
        # Match IMR and Name labels inside or within 6m of footprint
        buf = poly.buffer(6.0)
        imr = next((txt for pt, txt in imr_labels if buf.contains(pt)), None)
        names = [(lay, txt) for pt, lay, txt in name_labels if buf.contains(pt)]
        is_fie = any(lay == "N FIE" for lay, _ in names) or (
            758300 <= poly.centroid.x <= 758620 and 9816700 <= poly.centroid.y <= 9816930
        )
        if is_fie:
            fie_count += 1
        label = " / ".join(dict.fromkeys(txt for _, txt in names if len(txt) > 2)) or imr or f"Edificio {idx}"
        # Estimate height: 3 floors (10.5m) for main FIE blocks, 7.0m default
        height_m = 10.5 if (imr and ("B20" in imr or "B45" in imr or "B29" in imr)) else 7.0

        wgs_poly = to_wgs84(poly)
        features.append({
            "type": "Feature",
            "properties": {
                "id": f"bldg_{idx:03d}",
                "imr_code": imr,
                "name": label[:120],
                "is_fie": is_fie,
                "area_m2": round(poly.area, 1),
                "height_m": height_m,
                "base_height_m": 0.0,
            },
            "geometry": mapping(wgs_poly),
        })

    out_path = os.path.join(OUT_DIR, "campus_buildings.geojson")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump({"type": "FeatureCollection", "features": features}, f, ensure_ascii=False)
    print(f"Saved {len(features)} buildings ({fie_count} in FIE zone) -> {out_path}")


if __name__ == "__main__":
    main()
