import 'package:geo_connect_espoch/models/lugar.dart';
import 'package:latlong2/latlong.dart';

final LatLng centroCampus = LatLng(-1.6564101, -78.6787116);

// Puntos interiores de los edificios de assets/gis/campus_buildings.geojson.
final List<Lugar> lugaresCampus = [
  // bldg_120
  Lugar(
    nombre: 'Facultad de Informática y Electrónica',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.6554794, -78.6762293),
    descripcion: 'Aulas de la FIE.',
    accesible: 'Sin verificar',
  ),
  // bldg_031
  Lugar(
    nombre: 'Facultad de Ciencias Pecuarias',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.6550774, -78.6816768),
    descripcion: 'Aulas de Ciencias Pecuarias.',
    accesible: 'Sin verificar',
  ),
  // bldg_136
  Lugar(
    nombre: 'Facultad de Mecánica',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.6570127, -78.6757671),
    descripcion: 'Edificio de aulas de Mecánica.',
    accesible: 'Sin verificar',
  ),
  // bldg_071
  Lugar(
    nombre: 'Facultad de Ciencias',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.6567529, -78.6786520),
    descripcion: 'Edificio de aulas de Ciencias.',
    accesible: 'Sin verificar',
  ),
  // bldg_100
  Lugar(
    nombre: 'Facultad de Salud Pública',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.6606392, -78.6768223),
    descripcion: 'Edificio de administración de Salud Pública.',
    accesible: 'Sin verificar',
  ),
  // bldg_133
  Lugar(
    nombre: 'Facultad de Administración de Empresas',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.6574256, -78.6740236),
    descripcion: 'Laboratorios de cómputo de la FADE.',
    accesible: 'Sin verificar',
  ),
  // bldg_016
  Lugar(
    nombre: 'Facultad de Recursos Naturales',
    categoria: 'Facultad',
    ubicacion: LatLng(-1.6521811, -78.6833995),
    descripcion: 'Edificio de Ingeniería Forestal.',
    accesible: 'Sin verificar',
  ),
  // bldg_104
  Lugar(
    nombre: 'Biblioteca de la FADE',
    categoria: 'Servicio',
    ubicacion: LatLng(-1.6601525, -78.6759544),
    descripcion: 'Biblioteca de la Facultad de Administración de Empresas.',
    accesible: 'Sin verificar',
  ),
];
