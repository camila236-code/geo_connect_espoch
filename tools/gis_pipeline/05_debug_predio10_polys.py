import ezdxf
from collections import Counter

doc = ezdxf.readfile(r"C:\Users\PC\Downloads\fichas fie.dxf")
fie = doc.layouts.get("FIE")

lays = Counter()
for e in fie:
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
    if 518 <= x <= 558 and -292 <= y <= -266:
        lays[(e.dxf.layer, t)] += 1

print("All geometry layers in PB (518..558, -292..-266):")
for k, v in lays.most_common(20):
    print(" ", k, v)
