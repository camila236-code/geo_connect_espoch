import 'package:geo_connect_espoch/models/lugar.dart';
import 'package:latlong2/latlong.dart';

// Coordenadas tomadas del plano CAD institucional (assets/gis/campus_buildings.geojson),
// centroide de cada huella. No se inventan ubicaciones: si un edificio cambia,
// se vuelve a exportar el GeoJSON.

/// Centro del área de la FIE (no del campus completo), para abrir el mapa
/// directamente donde el usuario tiene sus clases.
final LatLng centroCampus = LatLng(-1.6557, -78.6761);

final List<Lugar> lugaresCampus = [
  Lugar(
    nombre: 'Facultad de Informática y Electrónica',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.656077, -78.675740),
    descripcion:
        'Edificio principal de la FIE según el plano institucional. '
        'Desde aquí se accede a los bloques con aulas y laboratorios.',
    accesible: 'Por validar',
  ),
  Lugar(
    nombre: 'Aulas de la FIE',
    categoria: 'Aulas',
    ubicacion: LatLng(-1.655480, -78.676231),
    descripcion:
        'Bloque de aulas de la Facultad de Informática y Electrónica.',
    accesible: 'Por validar',
  ),
  Lugar(
    nombre: 'Laboratorio de Industria 4.0 y Robótica',
    categoria: 'Laboratorio',
    ubicacion: LatLng(-1.655716, -78.676606),
    descripcion:
        'Laboratorio de la FIE para prácticas de automatización y robótica.',
    accesible: 'Por validar',
  ),
  Lugar(
    nombre: 'Laboratorio de Diseño Gráfico',
    categoria: 'Laboratorio',
    ubicacion: LatLng(-1.655230, -78.676530),
    descripcion: 'Laboratorio de diseño gráfico de la FIE.',
    accesible: 'Por validar',
  ),
  Lugar(
    nombre: 'Laboratorios de Mecánica (FIE)',
    categoria: 'Laboratorio',
    ubicacion: LatLng(-1.656781, -78.675535),
    descripcion:
        'Edificio de laboratorios compartido con la Facultad de Mecánica.',
    accesible: 'Por validar',
  ),
];
