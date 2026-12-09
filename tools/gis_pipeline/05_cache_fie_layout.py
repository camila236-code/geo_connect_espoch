import json
import os
import ezdxf

DXF_PATH = r"C:\Users\PC\Downloads\fichas fie.dxf"
OUT_PATH = os.path.join(os.path.dirname(__file__), "out", "fie_layout_cache.json")

doc = ezdxf.readfile(DXF_PATH)
fie = doc.layouts.get("FIE")

lines = []
lwpolys = []
texts = []

for e in fie:
    if e.dxf.layer != "AE - Bloques detalles":
        continue
    t = e.dxftype()
    if t == "LINE":
        lines.append([[e.dxf.start.x, e.dxf.start.y], [e.dxf.end.x, e.dxf.end.y]])
    elif t == "LWPOLYLINE":
        pts = [list(p) for p in e.get_points("xy")]
        if pts:
            lwpolys.append({"closed": bool(e.closed), "pts": pts})
    elif t in ("TEXT", "MTEXT"):
        txt = e.plain_text() if t == "MTEXT" else e.dxf.text
        txt = " ".join(txt.split()).strip()
        if txt:
            texts.append({"x": e.dxf.insert.x, "y": e.dxf.insert.y, "text": txt})

with open(OUT_PATH, "w", encoding="utf-8") as f:
    json.dump({"lines": lines, "lwpolys": lwpolys, "texts": texts}, f, ensure_ascii=False)

print(f"Cached Layout FIE ('AE - Bloques detalles'): {len(lines)} lines, {len(lwpolys)} lwpolys, {len(texts)} texts -> {OUT_PATH}")
