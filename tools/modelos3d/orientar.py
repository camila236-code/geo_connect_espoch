"""Mide cuánto hay que girar cada modelo 3D para que encaje en su edificio.

Compara la losa de la planta baja del modelo (vista desde arriba) con la huella
del edificio en assets/gis/campus_buildings.geojson, probando giros de 1 grado.
El resultado va en `rotacion` de lib/modules/geo/modelos_3d.dart.

Uso (desde la raíz del repo, con numpy y shapely):
    python tools/modelos3d/orientar.py Modular_de_aulas.glb=bldg_120 ...
"""
import json, struct, math, sys
import numpy as np
from shapely.geometry import Polygon, MultiPolygon
from shapely.ops import unary_union
from shapely import affinity

TIPOS = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NCOMP = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}

def leer(glb):
    b = open(glb, 'rb').read()
    n = struct.unpack('<I', b[12:16])[0]
    j = json.loads(b[20:20 + n])
    off = 20 + n
    lbin = struct.unpack('<I', b[off:off + 4])[0]
    binario = b[off + 8: off + 8 + lbin]
    return j, binario

def accesor(j, binario, i):
    a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]
    dt = TIPOS[a['componentType']]; nc = NCOMP[a['type']]
    ini = v.get('byteOffset', 0) + a.get('byteOffset', 0)
    paso = v.get('byteStride', 0)
    if paso and paso != np.dtype(dt).itemsize * nc:
        filas = [np.frombuffer(binario, dt, nc, ini + k * paso) for k in range(a['count'])]
        return np.array(filas)
    return np.frombuffer(binario, dt, a['count'] * nc, ini).reshape(-1, nc) if nc > 1 else np.frombuffer(binario, dt, a['count'], ini)

def losa(glb, sufijo='_Planta_baja'):
    j, binario = leer(glb)
    tris = []
    def recorrer(k, t):
        nd = j['nodes'][k]; tt = t + np.array(nd.get('translation', [0, 0, 0]))
        if 'mesh' in nd:
            for pr in j['meshes'][nd['mesh']]['primitives']:
                pos = accesor(j, binario, pr['attributes']['POSITION']).astype(float) + tt
                idx = accesor(j, binario, pr['indices']) if 'indices' in pr else np.arange(len(pos))
                tri = pos[np.asarray(idx).reshape(-1, 3)]
                nrm = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
                ln = np.linalg.norm(nrm, axis=1) + 1e-12
                horiz = np.abs(nrm[:, 1] / ln) > 0.95
                bajo = tri[:, :, 1].max(axis=1) < 0.6
                tris.extend(tri[horiz & bajo])
        for c in nd.get('children', []): recorrer(c, tt)
    raiz = [i for i in j['scenes'][0]['nodes'] if j['nodes'][i]['name'].endswith(sufijo)][0]
    recorrer(raiz, np.zeros(3))
    # Planta vista desde arriba: este = x, norte = -z.
    polis = [Polygon([(p[0], -p[2]) for p in t]).buffer(0.05) for t in tris]
    return unary_union([p for p in polis if p.area > 0]).buffer(-0.05)

def huella(geo, ident):
    d = json.load(open(geo, encoding='utf-8'))
    f = next(f for f in d['features'] if f['properties']['id'] == ident)
    g = f['geometry']; c = g['coordinates']
    anillo = c[0] if g['type'] == 'Polygon' else c[0][0]
    lat0, lon0 = anillo[0][1], anillo[0][0]
    mx = 111320 * math.cos(math.radians(lat0)); my = 110540
    return Polygon([((q[0] - lon0) * mx, (q[1] - lat0) * my) for q in anillo])

for glb, ident in [a.split('=') for a in sys.argv[1:]]:
    m = losa(f'assets/modelos3d/{glb}'); h = huella('assets/gis/campus_buildings.geojson', ident)
    hc = affinity.translate(h, -h.centroid.x, -h.centroid.y)
    mejor = (0, 0)
    for g in range(0, 360):
        r = affinity.rotate(m, g, origin=(0, 0))
        r = affinity.translate(r, -r.centroid.x, -r.centroid.y)
        iou = r.intersection(hc).area / r.union(hc).area
        if iou > mejor[0]: mejor = (iou, g)
    rc = affinity.rotate(m, mejor[1], origin=(0, 0)).centroid
    print(f'{glb} -> {ident}: giro absoluto {mejor[1]}°, IoU {mejor[0]:.2f}, área modelo {m.area:.0f} m², huella {h.area:.0f} m², centro del modelo girado ({rc.x:.1f}, {rc.y:.1f}) m')
