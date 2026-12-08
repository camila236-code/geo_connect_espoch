import json
import ezdxf
from pyproj import Transformer
from shapely.geometry import shape
from shapely.ops import transform
from collections import Counter

# 1. Inspect FIE buildings in campus_buildings.geojson
with open(r"tools\gis_pipeline\out\campus_buildings.geojson", encoding="utf-8") as f:
    gj = json.load(f)

to_utm = Transformer.from_crs("EPSG:4326", "EPSG:32717", always_xy=True)
print("=== FIE BUILDINGS IN campus_buildings.geojson ===")
for feat in gj["features"]:
    p = feat["properties"]
    if p["is_fie"]:
        g = transform(lambda x, y: to_utm.transform(x, y), shape(feat["geometry"]))
        print(f"  {p['id']} | IMR={p['imr_code']} | area={p['area_m2']}m2 | bbox={tuple(round(v, 1) for v in g.bounds)} | {p['name']}")

# 2. Inspect Predio 10 (X: 512..565) in Layout FIE
doc = ezdxf.readfile(r"C:\Users\PC\Downloads\fichas fie.dxf")
fie = doc.layouts.get("FIE")
print("\n=== PREDIO 10 FLOOR HEADERS & GEOMETRY ===")
for e in fie.query("TEXT MTEXT"):
    pos = e.dxf.insert
    if 512 <= pos.x <= 565 and -490 <= pos.y <= -240:
        txt = e.plain_text() if e.dxftype() == "MTEXT" else e.dxf.text
        txt = " ".join(txt.split())
        if "PLANTA" in txt.upper() or "CONTIENE" in txt.upper():
            print(f"  ({pos.x:.1f}, {pos.y:.1f}) {txt[:80]}")

cnt = Counter()
for e in fie:
    if e.dxf.layer in ("AE - Bloques detalles", "AE - filo de bloque", "FILO - INFORMATICA Y ELEC"):
        t = e.dxftype()
        if t == "LINE":
            x, y = e.dxf.start.x, e.dxf.start.y
        elif t == "LWPOLYLINE":
            pts = list(e.get_points("xy"))
            if not pts:
                continue
            x, y = pts[0]
        else:
            continue
        if 512 <= x <= 565 and -415 <= y <= -245:
            cnt[(e.dxf.layer, t)] += 1
print("Predio 10 geometry counts:", dict(cnt))
