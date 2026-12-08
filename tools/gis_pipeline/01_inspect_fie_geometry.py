import ezdxf
from collections import Counter

path = r"C:\Users\PC\Downloads\fichas fie.dxf"
doc = ezdxf.readfile(path)
msp = doc.modelspace()
fie_lay = doc.layouts.get("FIE")

print("=== 1. FIE BUILDING LABELS IN MODELSPACE (IDENTIFICACION IMR + N FIE) ===")
for e in msp.query("TEXT MTEXT"):
    pos = e.dxf.insert
    if 758250 <= pos.x <= 758650 and 9816650 <= pos.y <= 9816950:
        if e.dxf.layer in ("IDENTIFICACION IMR", "N FIE", "NOMBRE PREDIO"):
            txt = e.plain_text() if e.dxftype() == "MTEXT" else e.dxf.text
            txt = " ".join(txt.split())
            print(f"  ({pos.x:.2f}, {pos.y:.2f}) [{e.dxf.layer}] {txt}")

print("\n=== 2. CLOSED LWPOLYLINE IN MODELSPACE NEAR FIE ===")
closed_cnt = 0
for e in msp.query("LWPOLYLINE"):
    if e.dxf.layer in ("EDIFICIOS", "AE - Construcciones", "FACULTAD DE INFORMATICA Y ELECTRONICA"):
        pts = list(e.get_points("xy"))
        if not pts:
            continue
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        cx, cy = sum(xs) / len(xs), sum(ys) / len(ys)
        if 758250 <= cx <= 758650 and 9816650 <= cy <= 9816950:
            closed_cnt += 1
            print(f"  layer={e.dxf.layer!r} closed={e.closed} pts={len(pts)} center=({cx:.1f},{cy:.1f}) bbox=({min(xs):.1f}..{max(xs):.1f}, {min(ys):.1f}..{max(ys):.1f})")
print("Total FIE LWPOLYLINEs:", closed_cnt)

print("\n=== 3. LAYOUT 'FIE' - EDIFICIO PRINCIPAL (X: 460..530) & AULAS (X: 520..580) ===")
for e in fie_lay.query("TEXT MTEXT"):
    pos = e.dxf.insert
    if 460 <= pos.x <= 575 and -520 <= pos.y <= -200:
        txt = e.plain_text() if e.dxftype() == "MTEXT" else e.dxf.text
        txt = " ".join(txt.split())
        if txt:
            print(f"  ({pos.x:.1f}, {pos.y:.1f}) [{e.dxf.layer}] {txt[:90]}")

print("\n=== 4. LAYOUT 'FIE' LWPOLYLINE LAYERS IN PREDIO 09 (X: 460..520, Y: -490..-250) ===")
lay_cnt = Counter()
closed_in_p09 = 0
for e in fie_lay.query("LWPOLYLINE"):
    pts = list(e.get_points("xy"))
    if not pts:
        continue
    cx = sum(p[0] for p in pts) / len(pts)
    cy = sum(p[1] for p in pts) / len(pts)
    if 460 <= cx <= 520 and -490 <= cy <= -250:
        lay_cnt[e.dxf.layer] += 1
        if e.closed:
            closed_in_p09 += 1
print("Layers:", dict(lay_cnt.most_common(15)), "closed:", closed_in_p09)
