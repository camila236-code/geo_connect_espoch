import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geo_connect_espoch/models/lugar.dart';
import 'package:geo_connect_espoch/modules/geo/datos_aulas.dart';
import 'package:geo_connect_espoch/modules/geo/datos_campus.dart';
import 'package:geo_connect_espoch/widgets/controles_mapa.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';
import 'package:geo_connect_espoch/widgets/ficha_mapa.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// Mapa OSM del campus con marcadores, fichas de lugar y rutas peatonales.
class GeoPage extends StatefulWidget {
  const GeoPage({super.key});

  @override
  State<GeoPage> createState() => _GeoPageState();
}

class _GeoPageState extends State<GeoPage> {
  final MapController _mapController = MapController();
  late final StreamSubscription<List<ConnectivityResult>> _conectividadSub;

  LatLng _centro = centroCampus;
  LatLng? _miUbicacion;
  bool _enLinea = true;
  bool _buscandoUbicacion = false;
  String? _aviso;

  @override
  void initState() {
    super.initState();
    _conectividadSub = Connectivity().onConnectivityChanged.listen((
      resultados,
    ) {
      if (!mounted) return;
      setState(() => _enLinea = _hayRed(resultados));
    });
    _verificarRed();
  }

  bool _hayRed(List<ConnectivityResult> resultados) => resultados.any(
    (r) => r == ConnectivityResult.wifi || r == ConnectivityResult.mobile,
  );

  Future<void> _verificarRed() async {
    final resultados = await Connectivity().checkConnectivity();
    if (!mounted) return;
    setState(() => _enLinea = _hayRed(resultados));
  }

  Future<void> _irAMiUbicacion() async {
    setState(() {
      _buscandoUbicacion = true;
      _aviso = null;
    });

    try {
      final servicio = await Geolocator.isLocationServiceEnabled();
      if (!servicio) {
        _avisar('Activa el GPS del dispositivo para ver tu ubicación.');
        return;
      }

      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied ||
          permiso == LocationPermission.deniedForever) {
        _avisar('Permiso de ubicación denegado. Actívalo en Configuración.');
        return;
      }

      final posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final punto = LatLng(posicion.latitude, posicion.longitude);
      setState(() {
        _miUbicacion = punto;
        _centro = punto;
      });
      _mapController.move(punto, 16);
    } catch (_) {
      _avisar('No se pudo obtener la ubicación. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _buscandoUbicacion = false);
    }
  }

  void _avisar(String texto) {
    if (!mounted) return;
    setState(() => _aviso = texto);
  }

  List<Marker> _construirMarcadores() {
    final colores = Theme.of(context).colorScheme;
    final marcadores = <Marker>[
      for (final lugar in lugaresCampus)
        Marker(
          point: lugar.ubicacion,
          width: 44,
          height: 44,
          child: Semantics(
            button: true,
            label: 'Ver ${lugar.nombre}',
            child: GestureDetector(
              onTap: () => _mostrarLugar(lugar),
              child: Container(
                decoration: BoxDecoration(
                  color: colores.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.place, color: Colors.white, size: 26),
              ),
            ),
          ),
        ),
    ];

    final ubicacion = _miUbicacion;
    if (ubicacion != null) {
      marcadores.add(
        Marker(
          point: ubicacion,
          width: 36,
          height: 36,
          child: Semantics(
            label: 'Mi ubicación',
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.person_pin_circle, color: Colors.white),
            ),
          ),
        ),
      );
    }
    return marcadores;
  }

  void _mostrarLugar(Lugar lugar) {
    final bloques = edificiosDeLugar(lugar.nombre);
    mostrarFichaMapa(
      context: context,
      titulo: lugar.nombre,
      contenido: (contextoFicha) => [
        Text('Categoría: ${lugar.categoria}'),
        const SizedBox(height: 4),
        Text('Accesibilidad: ${lugar.accesible}'),
        const SizedBox(height: 4),
        Text(
          'Coordenadas: ${lugar.ubicacion.latitude.toStringAsFixed(5)}, '
          '${lugar.ubicacion.longitude.toStringAsFixed(5)}',
        ),
        const SizedBox(height: 12),
        Text(lugar.descripcion),
        const SizedBox(height: 20),
        if (bloques.isNotEmpty) ...[
          FilledButton.icon(
            onPressed: () {
              final destino = bloques.length == 1
                  ? '/bloque/${bloques.first.id}'
                  : '/facultad/${Uri.encodeComponent(lugar.nombre)}';
              Navigator.of(contextoFicha).pop();
              // Abre la ruta después de programar el cierre de la ficha.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) context.push(destino);
              });
            },
            icon: const Icon(Icons.signpost),
            label: const Text('Cómo llegar a un aula'),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton(
          onPressed: () {
            _mapController.move(lugar.ubicacion, 16);
            Navigator.of(contextoFicha).pop();
          },
          child: const Text('Centrar en el mapa'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _conectividadSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      // El mapa se ve detrás de las esquinas curvas de la cabecera.
      extendBodyBehindAppBar: true,
      appBar: EncabezadoPoli(
        titulo: 'GeoESPOCH',
        acciones: [
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: colores.onPrimary),
            onPressed: () => context.push('/map25d'),
            icon: const Icon(Icons.layers_outlined),
            label: const Text('Mapa 2.5D'),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: _centro, initialZoom: 15),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.geo_connect_espoch',
              ),
              PolylineLayer(
                polylines: [
                  for (final ruta in rutasCampus)
                    Polyline(
                      points: ruta.puntos,
                      color: colores.primary,
                      strokeWidth: 5,
                      borderStrokeWidth: 1,
                      borderColor: Colors.white,
                    ),
                ],
              ),
              MarkerLayer(markers: _construirMarcadores()),
            ],
          ),
          if (!_enLinea)
            PositionedDirectional(
              top: MediaQuery.paddingOf(context).top + EncabezadoPoli.alto + 12,
              start: 14,
              end: 14,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Chip(
                  backgroundColor: colores.surface,
                  avatar: Icon(Icons.wifi_off, color: colores.tertiary),
                  label: const Text('Mapa sin conexión'),
                ),
              ),
            ),
          PositionedDirectional(
            start: 14,
            end: 14,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_aviso case final aviso?)
                  Card(
                    color: colores.tertiaryContainer,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(aviso),
                    ),
                  ),
                ControlesMapa(
                  buscandoUbicacion: _buscandoUbicacion,
                  irAMiUbicacion: _irAMiUbicacion,
                  etiquetaUbicacion: 'Ir a mi ubicación',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
