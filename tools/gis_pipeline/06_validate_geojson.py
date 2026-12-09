import json
import os
from shapely.geometry import shape

OUT_DIR = os.path.join(os.path.dirname(__file__), "out")
files = [
    "campus_buildings.geojson",
    "fie_aulas_pb.geojson",
    "fie_aulas_p1.geojson",
    "fie_aulas_p2.geojson",
    "fie_aulas_all.geojson",
]

for fname in files:
    path = os.path.join(OUT_DIR, fname)
    with open(path, encoding="utf-8") as f:
        gj = json.load(f)
    feats = gj.get("features", [])
    invalid = 0
    xs, ys = [], []
    for ft in feats:
        g = shape(ft["geometry"])
        if not g.is_valid or g.is_empty:
            invalid += 1
        c = g.centroid
        xs.append(c.x)
        ys.append(c.y)
    kb = os.path.getsize(path) / 1024.0
    lon_range = (round(min(xs), 5), round(max(xs), 5)) if xs else ()
    lat_range = (round(min(ys), 5), round(max(ys), 5)) if ys else ()
    print(f"{fname}: {len(feats)} features, {kb:.1f} KB, invalid={invalid}, lon={lon_range}, lat={lat_range}")
