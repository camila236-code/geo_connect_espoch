import sys
import json
from pathlib import Path
from pypdf import PdfReader
from pypdf import Transformation
from pypdf.generic import ContentStream

sys.stdout.reconfigure(encoding="utf-8")
r = PdfReader(sys.argv[1])
out = Path("build/planos-fie")
out.mkdir(exist_ok=True)
pages = []
for i, page in enumerate(r.pages, 1):
    fields = []
    rotulos = []
    for annot in page.get("/Annots", []):
        a = annot.get_object()
        rect = list(map(float, a.get("/Rect", [])))
        if a.get("/Subtype") == "/FreeText":
            rotulos.append(dict(value=" ".join(a.get("/Contents", "").split()), rect=rect))
        elif a.get("/Subtype") == "/Widget":
            fields.append(dict(key=a.get("/T"), value=a.get("/V", ""), rect=rect))
    images = []
    paths, points, stack = [], [], []
    matrix = Transformation()
    color = (0, 0, 0)
    for args, op in ContentStream(page.get_contents(), r).operations:
        if op == b"q":
            stack.append((matrix, color))
        elif op == b"Q":
            matrix, color = stack.pop()
        elif op == b"cm":
            matrix = Transformation(tuple(map(float, args))).transform(matrix)
        elif op == b"rg":
            color = tuple(map(float, args))
        elif op == b"m":
            points = [matrix.apply_on(tuple(map(float, args)))]
        elif op == b"l":
            points.append(matrix.apply_on(tuple(map(float, args))))
        elif op in (b"B", b"B*", b"f", b"f*", b"b", b"b*"):
            if len(points) >= 3 and color == (0.93, 0.96, 1):
                paths.append(points)
            points = []
        elif op in (b"n", b"S", b"s", b"re"):
            points = []
    pages.append(dict(page=i, fields=fields, rotulos=rotulos, images=images, paths=paths, box=list(map(float, page.mediabox))))
    print(i, len(fields), sum(bool(f["value"]) for f in fields if not (f["key"] or "").endswith("notas")), images)
(out / "campos.json").write_text(json.dumps(pages, ensure_ascii=False, indent=2), encoding="utf-8")
