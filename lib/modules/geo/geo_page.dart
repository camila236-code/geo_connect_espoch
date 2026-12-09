import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geo_connect_espoch/models/lugar.dart';
import 'package:geo_connect_espoch/modules/geo/datos_aulas.dart';
import 'package:geo_connect_espoch/modules/geo/datos_campus.dart';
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
    _conectividadSub = Connectivity().onConnectivityChanged.listen((resultados) {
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
                  color: Colors.teal,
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Semantics(
            label: '${lugar.nombre}, ${lugar.categoria}',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lugar.nombre,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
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
                      Navigator.of(sheetContext).pop();
                      // Se navega en el siguiente frame para no mezclar el
                      // cierre del panel con el empuje de la nueva pantalla.
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) context.push(destino);
                      });
                    },
                    icon: const Icon(Icons.signpost),
                    label: const Text('Cómo llegar a un aula'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                OutlinedButton(
                  onPressed: () {
                    _mapController.move(lugar.ubicacion, 16);
                    Navigator.of(sheetContext).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Centrar en el mapa'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _conectividadSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GeoESPOCH'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver al menú',
          onPressed: () => context.go('/home'),
        ),
        actions: [
          IconButton(
            tooltip: 'Escanear QR del bloque',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => context.push('/qr'),
          ),
          TextButton.icon(
            onPressed: () => context.push('/map25d'),
            icon: const Icon(Icons.layers_outlined),
            label: const Text('Mapa 2.5D'),
          ),
          IconButton(
            tooltip: 'Ir a mi ubicación',
            icon: _buscandoUbicacion
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            onPressed: _buscandoUbicacion ? null : _irAMiUbicacion,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _centro,
              initialZoom: 15,
            ),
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
                      color: Colors.teal,
                      strokeWidth: 5,
                      borderStrokeWidth: 1,
                      borderColor: Colors.white,
                    ),
                ],
              ),
              MarkerLayer(markers: _construirMarcadores()),
            ],
          ),
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Semantics(
                  label: _enLinea
                      ? 'Conectado a la red'
                      : 'Sin red. El mapa puede no actualizarse',
                  child: Row(
                    children: [
                      Icon(
                        _enLinea ? Icons.wifi : Icons.wifi_off,
                        color: _enLinea ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _enLinea
                              ? 'En línea · toca un marcador para ver el lugar'
                              : 'Sin red · el mapa puede no actualizarse',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_aviso != null)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Card(
                color: Colors.orange.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_aviso!),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
