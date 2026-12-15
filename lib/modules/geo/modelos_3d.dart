import 'dart:math' as math;

/// Modelo 3D de un edificio, en `assets/modelos3d/`.
class Modelo3d {
  const Modelo3d(
    this.archivo,
    this.nombre, {
    required this.rotacion,
    this.validado = true,
    this.posicion,
  });

  final String archivo;
  final String nombre;

  /// Grados antihorarios, vistos desde arriba, que hay que girar el modelo
  /// para que su planta baja coincida con la huella del edificio en el mapa.
  /// Se miden con `tools/modelos3d/orientar.py`.
  final int rotacion;

  /// `false` mientras no se confirme que el modelo es de ese edificio.
  final bool validado;

  /// Centro del modelo cuando el edificio no tiene huella en el GeoJSON.
  final ({double lat, double lon})? posicion;
}

/// Modelos por `id` de `assets/gis/campus_buildings.geojson`. Entre paréntesis,
/// cuánto coincide la planta del modelo con la huella (orientar.py).
const modelosPorEdificio = <String, Modelo3d>{
  // 92 %.
  'bldg_120': Modelo3d(
    'Modular_de_aulas.glb',
    'Modular de aulas (B45)',
    rotacion: 139,
    posicion: (lat: -1.65548, lon: -78.67625),
  ),
  // 99 %.
  'bldg_121': Modelo3d(
    'Lab_Diseno_Grafico.glb',
    'Laboratorio de Diseño Gráfico (B46)',
    rotacion: 138,
    posicion: (lat: -1.65520, lon: -78.67656),
  ),
  // 90 %. EJEMPLO - VALIDAR: el GeoJSON lo llama «Laboratorio de Industria 4.0
  // y Robótica».
  'bldg_118': Modelo3d(
    'Lab_Electronica_Automatizacion.glb',
    'Laboratorio de Robótica y Electrónica (B47)',
    rotacion: 138,
    posicion: (lat: -1.65568, lon: -78.67665),
  ),
  // 62 %: misma forma (bloque escalonado con extremo redondo), pero el modelo
  // mide unas 1,25 veces la huella del GeoJSON por lado. Confirmado por el equipo.
  'bldg_139': Modelo3d(
    'FIE_Edificio_Principal.glb',
    'Edificio principal de la FIE (B20)',
    rotacion: 338,
    posicion: (lat: -1.65615, lon: -78.67589),
  ),
  // Centro y eje largo de la huella «FIE - Sistemas» en el mapa base.
  'abejita': Modelo3d(
    'Abejita.glb',
    'Abejita',
    rotacion: 319,
    posicion: (lat: -1.6560274, lon: -78.6790836),
  ),
  // Centros de las zonas roja, azul y rosa sobre el plano de OpenStreetMap.
  'ciencias_basicas': Modelo3d(
    'B44_Ciencias_Basicas.glb',
    'Ciencias Básicas (B44)',
    rotacion: 228,
    posicion: (lat: -1.6559335, lon: -78.6748022),
  ),
  'cafeteria_fie': Modelo3d(
    'Cafeteria_FIE.glb',
    'Cafetería de la FIE',
    rotacion: 48,
    posicion: (lat: -1.65595, lon: -78.67628),
  ),
  'diseno_grafico': Modelo3d(
    'Diseno_grafico.glb',
    'Aulas de Diseño Gráfico',
    rotacion: 48,
    posicion: (lat: -1.65655, lon: -78.67641),
  ),
};

/// Edificios del GeoJSON que no se dibujan en el Campus 3D porque su modelo
/// vecino ya los incluye. `bldg_119`: bloque en L pegado al Modular de aulas.
const edificiosOcultosEnCampus3d = {'bldg_119'};

/// Centro (centroide por áreas) de la huella de un edificio. `null` si la
/// geometría está vacía.
({double lat, double lon})? colocacionDeHuella(Map<String, dynamic> geometria) {
  final coords = geometria['coordinates'];
  if (coords is! List || coords.isEmpty) return null;
  final anillo =
      (geometria['type'] == 'MultiPolygon' ? coords[0][0] : coords[0])
          as List<dynamic>;
  if (anillo.length < 3) return null;

  // Metros locales alrededor del primer vértice (válido a escala de un edificio).
  final lat0 = (anillo[0][1] as num).toDouble();
  final lon0 = (anillo[0][0] as num).toDouble();
  final mx = 111320 * math.cos(lat0 * math.pi / 180);
  const my = 110540.0;
  final p = [
    for (final v in anillo)
      ((((v[0] as num) - lon0) * mx), (((v[1] as num) - lat0) * my)),
  ];

  var area = 0.0, cx = 0.0, cy = 0.0;
  for (var i = 0; i < p.length - 1; i++) {
    final c = p[i].$1 * p[i + 1].$2 - p[i + 1].$1 * p[i].$2;
    area += c;
    cx += (p[i].$1 + p[i + 1].$1) * c;
    cy += (p[i].$2 + p[i + 1].$2) * c;
  }
  if (area.abs() < 1e-9) return null;
  return (lat: lat0 + cy / (3 * area) / my, lon: lon0 + cx / (3 * area) / mx);
}
