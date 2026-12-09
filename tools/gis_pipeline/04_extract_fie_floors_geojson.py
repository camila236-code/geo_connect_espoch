import json
import os
from pyproj import Transformer
from shapely import affinity
from shapely.geometry import LineString, MultiPolygon, Point, Polygon, mapping, shape
from shapely.ops import transform, unary_union

OUT_DIR = os.path.join(os.path.dirname(__file__), "out")
CACHE_PATH = os.path.join(OUT_DIR, "fie_layout_cache.json")
CAMPUS_GJ = os.path.join(OUT_DIR, "campus_buildings.geojson")

to_utm = Transformer.from_crs("EPSG:4326", "EPSG:32717", always_xy=True)
to_wgs = Transformer.from_crs("EPSG:32717", "EPSG:4326", always_xy=True)


def classify_space(name: str) -> str:
    up = name.upper()
    if "AULA" in up:
        return "aula"
    if "LAB" in up or "CÓMPUTO" in up or "COMPUTO" in up:
        return "laboratorio"
    if "BAÑO" in up or "BANO" in up or "SSHH" in up or "S.H" in up:
        return "bano"
    if "GRADA" in up or "ESCALERA" in up or "SUBE" in up:
        return "gradas"
    if "ASCENSOR" in up:
        return "ascensor"
    if "PROFESOR" in up or "OFICINA" in up or "DIRECC" in up:
        return "oficina"
    if "HALL" in up or "PASILLO" in up or "ACCESO" in up:
        return "circulacion"
    return "servicio"


def fit_to_target(geoms, target_poly):
    union_src = unary_union(geoms)
    sminx, sminy, smaxx, smaxy = union_src.bounds
    tminx, tminy, tmaxx, tmaxy = target_poly.bounds
    sw = max(smaxx - sminx, 1e-6)
    sh = max(smaxy - sminy, 1e-6)
    tw = tmaxx - tminx
    th = tmaxy - tminy
    scale = min(tw / sw, th / sh)
    scx, scy = (sminx + smaxx) / 2.0, (sminy + smaxy) / 2.0
    tcx, tcy = target_poly.centroid.x, target_poly.centroid.y

    fitted = []
    for g in geoms:
        g1 = affinity.translate(g, xoff=-scx, yoff=-scy)
        g2 = affinity.scale(g1, xfact=scale, yfact=scale, origin=(0, 0))
        g3 = affinity.translate(g2, xoff=tcx, yoff=tcy)
        fitted.append(g3)
    return fitted


def fill_exterior_holes(geom):
    if isinstance(geom, Polygon):
        return Polygon(geom.exterior)
    if isinstance(geom, MultiPolygon):
        return unary_union([Polygon(g.exterior) for g in geom.geoms])
    return geom


def extract_floor(cache, x_range, y_range, floor_num, floor_label, target_poly, buf_r=0.55):
    xmin, xmax = x_range
    ymin, ymax = y_range

    wall_lines = []
    for p1, p2 in cache["lines"]:
        sx, sy = p1
        ex, ey = p2
        if xmin <= sx <= xmax and ymin <= sy <= ymax and xmin <= ex <= xmax and ymin <= ey <= ymax:
            if (sx, sy) != (ex, ey):
                wall_lines.append(LineString([(sx, sy), (ex, ey)]))

    for poly in cache["lwpolys"]:
        pts = poly["pts"]
        cx = sum(p[0] for p in pts) / len(pts)
        cy = sum(p[1] for p in pts) / len(pts)
        if not (xmin <= cx <= xmax and ymin <= cy <= ymax):
            continue
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        if poly["closed"] and (max(xs) - min(xs)) * (max(ys) - min(ys)) < 0.8:
            continue
        if len(pts) >= 2:
            seq = pts + ([pts[0]] if poly["closed"] else [])
            wall_lines.append(LineString(seq))

    if not wall_lines:
        return []

    walls_union = unary_union(wall_lines)
    wall_mask = walls_union.buffer(buf_r)
    outer_shell = fill_exterior_holes(wall_mask)
    rooms_geom = outer_shell.difference(wall_mask)

    raw_rooms = []
    candidates = list(rooms_geom.geoms) if isinstance(rooms_geom, MultiPolygon) else [rooms_geom]
    for g in candidates:
        if isinstance(g, Polygon) and g.area >= 0.8:
            expanded = g.buffer(buf_r * 0.7).intersection(outer_shell).simplify(0.05, preserve_topology=True)
            if isinstance(expanded, Polygon) and expanded.area >= 1.5:
                raw_rooms.append(expanded)

    if not raw_rooms:
        return []

    floor_texts = []
    for t in cache["texts"]:
        if xmin <= t["x"] <= xmax and ymin <= t["y"] <= ymax:
            up = t["text"].upper()
            if up in ("PLANTA BAJA", "PRIMERA PLANTA ALTA", "SEGUNDA PLANTA ALTA", "SUBE"):
                continue
            floor_texts.append((Point(t["x"], t["y"]), t["text"]))

    fitted_rooms = fit_to_target(raw_rooms, target_poly)
    base_h = floor_num * 3.5
    top_h = base_h + 3.2

    features = []
    for idx, (src_poly, utm_poly) in enumerate(zip(raw_rooms, fitted_rooms), start=1):
        labels = [txt for pt, txt in floor_texts if src_poly.buffer(0.8).contains(pt)]
        name = " / ".join(dict.fromkeys(labels)) if labels else f"Espacio {floor_label}-{idx}"
        category = classify_space(name)
        wgs_poly = transform(lambda x, y: to_wgs.transform(x, y), utm_poly)
        wgs_centroid = wgs_poly.centroid

        features.append({
            "type": "Feature",
            "properties": {
                "id": f"fie_b45_f{floor_num}_{idx:02d}",
                "building_id": "bldg_120",
                "imr_code": "IMR B45/E02",
                "floor": floor_num,
                "floor_label": floor_label,
                "name": name,
                "category": category,
                "height_m": top_h,
                "base_height_m": base_h,
                "centroid_lon": round(wgs_centroid.x, 7),
                "centroid_lat": round(wgs_centroid.y, 7),
            },
            "geometry": mapping(wgs_poly),
        })
    return features


def main():
    with open(CAMPUS_GJ, encoding="utf-8") as f:
        gj = json.load(f)
    b120 = next(ft for ft in gj["features"] if ft["properties"]["id"] == "bldg_120")
    target_poly = transform(lambda x, y: to_utm.transform(x, y), shape(b120["geometry"]))

    with open(CACHE_PATH, encoding="utf-8") as f:
        cache = json.load(f)

    floors = [
        (0, "PB", (515.0, 560.0), (-293.0, -264.0), "fie_aulas_pb.geojson"),
        (1, "P1", (515.0, 560.0), (-322.0, -293.5), "fie_aulas_p1.geojson"),
        (2, "P2", (515.0, 560.0), (-380.0, -346.0), "fie_aulas_p2.geojson"),
    ]

    all_features = []
    for fnum, flabel, xr, yr, fname in floors:
        feats = extract_floor(cache, xr, yr, fnum, flabel, target_poly, buf_r=0.55)
        out_file = os.path.join(OUT_DIR, fname)
        with open(out_file, "w", encoding="utf-8") as f:
            json.dump({"type": "FeatureCollection", "features": feats}, f, ensure_ascii=False)
        names_list = [ft["properties"]["name"] for ft in feats]
        named = sum(1 for n in names_list if not n.startswith("Espacio "))
        print(f"Floor {flabel}: {len(feats)} rooms ({named} named) -> {names_list}")
        all_features.extend(feats)

    all_path = os.path.join(OUT_DIR, "fie_aulas_all.geojson")
    with open(all_path, "w", encoding="utf-8") as f:
        json.dump({"type": "FeatureCollection", "features": all_features}, f, ensure_ascii=False)
    print(f"Combined FIE Aulas spaces: {len(all_features)} -> {all_path}")


if __name__ == "__main__":
    main()
