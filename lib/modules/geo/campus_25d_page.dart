import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:geo_connect_espoch/widgets/controles_mapa.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';
import 'package:geo_connect_espoch/widgets/ficha_mapa.dart';
import 'package:material_ui/material_ui.dart';

/// Elemento buscable (espacio interior FIE o edificio del campus).
class _EspacioBuscable {
  const _EspacioBuscable({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.subtitulo,
    required this.lat,
    required this.lon,
    this.piso,
  });

  final String id;
  final String nombre;
  final String categoria;
  final String subtitulo;
  final double lat;
  final double lon;
  final int? piso;
}

/// Mapa interactivo 2.5D del campus ESPOCH con piloto detallado de la FIE.
class Campus25dPage extends StatefulWidget {
  const Campus25dPage({super.key});

  @override
  State<Campus25dPage> createState() => _Campus25dPageState();
}

class _Campus25dPageState extends State<Campus25dPage> {
  static const LatLng _centroFie = LatLng(-1.65555, -78.67625);
  static const LatLng _centroAulasFie = LatLng(-1.65550, -78.67623);
  static const String _srcCampus = 'espoch-campus-src';
  static const String _srcFieSpaces = 'fie-spaces-src';
  static const String _lyrCampus = 'espoch-campus-3d';
  static const String _lyrFieSpaces = 'fie-spaces-3d';
  static const String _lyrFieLabels = 'fie-spaces-labels';

  // Estilo MapLibre inline: funciona 100% offline con fondo limpio y, si hay red,
  // usa Esri World Light Gray Base (sin clave API ni marca de agua).
  static final String _estiloBaseJson = jsonEncode({
    'version': 8,
    'name': 'ESPOCH 2.5D',
    'sources': {
      'esri': {
        'type': 'raster',
        'tiles': [
          'https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{z}/{y}/{x}',
        ],
        'tileSize': 256,
        'maxzoom': 16,
        'attribution': '© Esri © OpenStreetMap',
      },
    },
    'layers': [
      {
        'id': 'bg',
        'type': 'background',
        'paint': {'background-color': '#EEF2F6'},
      },
      {
        'id': 'esri-tiles',
        'type': 'raster',
        'source': 'esri',
        'paint': {'raster-opacity': 0.9},
      },
    ],
  });

  MapLibreMapController? _controller;
  final TextEditingController _busquedaCtrl = TextEditingController();
  late final FocusNode _busquedaFoco = FocusNode()
    ..addListener(() => setState(() {}));

  Map<String, dynamic>? _campusGeoJson;
  Map<String, dynamic>? _fieAllGeoJson;
  List<_EspacioBuscable> _indiceBusqueda = [];
  List<_EspacioBuscable> _resultados = [];

  /// `null` = Vista Exterior (todo el campus 2.5D); `0/1/2` = PB/P1/P2 de FIE.
  int? _pisoActivo;
  bool _estiloListo = false;
  bool _gpsActivo = false;
  bool _buscandoGps = false;

  @override
  void initState() {
    super.initState();
    _cargarGeoJsonLocal();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    _busquedaFoco.dispose();
    super.dispose();
  }

  Future<void> _cargarGeoJsonLocal() async {
    final campusRaw = await rootBundle.loadString(
      'assets/gis/campus_buildings.geojson',
    );
    final fieRaw = await rootBundle.loadString(
      'assets/gis/fie_aulas_all.geojson',
    );

    final campus = jsonDecode(campusRaw) as Map<String, dynamic>;
    final fie = jsonDecode(fieRaw) as Map<String, dynamic>;

    final indice = <_EspacioBuscable>[];
    for (final ft in (fie['features'] as List<dynamic>)) {
      final p = ft['properties'] as Map<String, dynamic>;
      final nombre = p['name'] as String;
      if (nombre.startsWith('Espacio ')) continue;
      indice.add(
        _EspacioBuscable(
          id: p['id'] as String,
          nombre: nombre,
          categoria: p['category'] as String,
          subtitulo: 'FIE · ${p['floor_label']} (${p['imr_code']})',
          lat: (p['centroid_lat'] as num).toDouble(),
          lon: (p['centroid_lon'] as num).toDouble(),
          piso: p['floor'] as int,
        ),
      );
    }

    for (final ft in (campus['features'] as List<dynamic>)) {
      final p = ft['properties'] as Map<String, dynamic>;
      final nombre = p['name'] as String;
      final geom = ft['geometry'] as Map<String, dynamic>;
      final centro = _centroideAproximado(geom);
      if (centro == null) continue;
      final imr = p['imr_code'] as String?;
      indice.add(
        _EspacioBuscable(
          id: p['id'] as String,
          nombre: nombre,
          categoria: (p['is_fie'] == true) ? 'fie' : 'edificio',
          subtitulo: imr != null ? 'Campus ESPOCH · $imr' : 'Campus ESPOCH',
          lat: centro.latitude,
          lon: centro.longitude,
        ),
      );
    }

    if (!mounted) return;
    setState(() {
      _campusGeoJson = campus;
      _fieAllGeoJson = fie;
      _indiceBusqueda = indice;
    });

    if (_estiloListo) {
      await _pintarCapas();
    }
  }

  LatLng? _centroideAproximado(Map<String, dynamic> geom) {
    final coords = geom['coordinates'];
    if (coords is! List || coords.isEmpty) return null;
    final ring = geom['type'] == 'MultiPolygon'
        ? (coords[0][0] as List<dynamic>)
        : (coords[0] as List<dynamic>);
    if (ring.isEmpty) return null;
    var sx = 0.0;
    var sy = 0.0;
    for (final pt in ring) {
      sx += (pt[0] as num).toDouble();
      sy += (pt[1] as num).toDouble();
    }
    return LatLng(sy / ring.length, sx / ring.length);
  }

  Future<void> _alCargarEstilo() async {
    _estiloListo = true;
    await _pintarCapas();
  }

  Future<void> _pintarCapas() async {
    final ctrl = _controller;
    if (ctrl == null || _campusGeoJson == null || _fieAllGeoJson == null) {
      return;
    }

    await ctrl.addGeoJsonSource(_srcCampus, _campusGeoJson!);
    await ctrl.addFillExtrusionLayer(
      _srcCampus,
      _lyrCampus,
      const FillExtrusionLayerProperties(
        fillExtrusionColor: [
          'case',
          [
            '==',
            ['get', 'is_fie'],
            true,
          ],
          '#A62230',
          '#94A3B8',
        ],
        fillExtrusionHeight: ['get', 'height_m'],
        fillExtrusionBase: ['get', 'base_height_m'],
        fillExtrusionOpacity: 0.88,
      ),
    );

    await ctrl.addGeoJsonSource(_srcFieSpaces, _fieAllGeoJson!);
    await ctrl.addFillExtrusionLayer(
      _srcFieSpaces,
      _lyrFieSpaces,
      const FillExtrusionLayerProperties(
        fillExtrusionColor: [
          'match',
          ['get', 'category'],
          'aula',
          '#3949AB',
          'laboratorio',
          '#00897B',
          'bano',
          '#F59E0B',
          'oficina',
          '#10B981',
          'gradas',
          '#8E24AA',
          'circulacion',
          '#64748B',
          '#FB8C00',
        ],
        fillExtrusionHeight: 3.4,
        fillExtrusionBase: 0.0,
        fillExtrusionOpacity: 0.94,
      ),
      filter: [
        '==',
        ['get', 'floor'],
        _pisoActivo ?? -1,
      ],
    );

    await ctrl.addSymbolLayer(
      _srcFieSpaces,
      _lyrFieLabels,
      const SymbolLayerProperties(
        textField: ['get', 'name'],
        textSize: 11.0,
        textColor: '#0F172A',
        textHaloColor: '#FFFFFF',
        textHaloWidth: 1.6,
        textAllowOverlap: false,
      ),
      filter: [
        '==',
        ['get', 'floor'],
        _pisoActivo ?? -1,
      ],
    );
  }

  Future<void> _seleccionarPiso(int? piso, {bool animarCamara = true}) async {
    setState(() => _pisoActivo = piso);
    final ctrl = _controller;
    if (ctrl == null || !_estiloListo) return;

    await ctrl.setLayerFilter(
      _lyrCampus,
      piso != null
          ? [
              '!=',
              ['get', 'id'],
              'bldg_120',
            ]
          : ['has', 'id'],
    );
    await ctrl.setLayerFilter(_lyrFieSpaces, [
      '==',
      ['get', 'floor'],
      piso ?? -1,
    ]);
    await ctrl.setLayerFilter(_lyrFieLabels, [
      '==',
      ['get', 'floor'],
      piso ?? -1,
    ]);

    if (animarCamara && piso != null) {
      await ctrl.animateCamera(
        CameraUpdate.newCameraPosition(
          const CameraPosition(
            target: _centroAulasFie,
            zoom: 18.8,
            tilt: 54.0,
            bearing: -18.0,
          ),
        ),
        duration: const Duration(milliseconds: 650),
      );
    }
  }

  void _filtrarBusqueda(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _resultados = []);
      return;
    }
    final matches = _indiceBusqueda
        .where((item) {
          return item.nombre.toLowerCase().contains(q) ||
              item.subtitulo.toLowerCase().contains(q);
        })
        .take(8)
        .toList();
    setState(() => _resultados = matches);
  }

  Future<void> _irAEspacio(_EspacioBuscable item) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _resultados = [];
      _busquedaCtrl.text = item.nombre;
    });

    if (item.piso != null) {
      await _seleccionarPiso(item.piso, animarCamara: false);
    }
    await _controller?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(item.lat, item.lon),
          zoom: item.piso != null ? 19.8 : 18.2,
          tilt: 55.0,
          bearing: -18.0,
        ),
      ),
      duration: const Duration(milliseconds: 700),
    );

    if (!mounted) return;
    _mostrarFicha(
      titulo: item.nombre,
      subtitulo: item.subtitulo,
      categoria: item.categoria,
      lat: item.lat,
      lon: item.lon,
    );
  }

  Future<void> _alTocarMapa(math.Point<double> point, LatLng coords) async {
    final ctrl = _controller;
    if (ctrl == null) return;
    final feats = await ctrl.queryRenderedFeatures(point, [
      _lyrFieSpaces,
      _lyrCampus,
    ], null);
    if (feats.isEmpty || !mounted) return;

    final first = feats.first as Map<dynamic, dynamic>;
    final props = Map<String, dynamic>.from(first['properties'] as Map);
    final nombre = (props['name'] as String?) ?? 'Edificio ESPOCH';

    if (props['id'] == 'bldg_120' && _pisoActivo == null) {
      await _seleccionarPiso(0);
      return;
    }

    final imr = props['imr_code'] as String?;
    final piso = props['floor_label'] as String?;
    final subtitulo = piso != null
        ? 'FIE · Piso $piso${imr != null ? ' ($imr)' : ''}'
        : (imr != null ? 'Campus ESPOCH · $imr' : 'Campus ESPOCH');

    _mostrarFicha(
      titulo: nombre,
      subtitulo: subtitulo,
      categoria:
          (props['category'] as String?) ??
          (props['is_fie'] == true ? 'fie' : 'edificio'),
      lat: coords.latitude,
      lon: coords.longitude,
    );
  }

  void _mostrarFicha({
    required String titulo,
    required String subtitulo,
    required String categoria,
    required double lat,
    required double lon,
  }) {
    mostrarFichaMapa(
      context: context,
      titulo: titulo,
      contenido: (contextoFicha) => [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Chip(
            label: Text(categoria.toUpperCase()),
            visualDensity: VisualDensity.compact,
          ),
        ),
        Text(subtitulo, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 6),
        Text(
          'Coordenadas: ${lat.toStringAsFixed(6)}, ${lon.toStringAsFixed(6)}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (subtitulo.contains('FIE')) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(contextoFicha).pop();
              context.push(
                '/facultad/${Uri.encodeComponent('Facultad de Informática y Electrónica')}',
              );
            },
            icon: const Icon(Icons.signpost),
            label: const Text('Ver bloques y pasos de la FIE'),
          ),
        ],
      ],
    );
  }

  Future<void> _irAMiUbicacion() async {
    setState(() => _buscandoGps = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _avisar('Activa el GPS del dispositivo para ubicarte en el campus.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _avisar('Permiso de ubicación denegado.');
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      setState(() => _gpsActivo = true);
      await _controller?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(pos.latitude, pos.longitude),
            zoom: 18.0,
            tilt: 50.0,
          ),
        ),
        duration: const Duration(milliseconds: 650),
      );
    } catch (_) {
      _avisar('No se pudo obtener la ubicación GPS.');
    } finally {
      if (mounted) setState(() => _buscandoGps = false);
    }
  }

  void _avisar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return Scaffold(
      // El mapa se ve detrás de las esquinas curvas de la cabecera.
      extendBodyBehindAppBar: true,
      appBar: EncabezadoPoli(
        titulo: 'Campus ESPOCH 2.5D',
        acciones: [
          IconButton(
            icon: const Icon(Icons.center_focus_strong),
            tooltip: 'Vista general FIE',
            onPressed: () {
              _seleccionarPiso(null, animarCamara: false);
              _controller?.animateCamera(
                CameraUpdate.newCameraPosition(
                  const CameraPosition(
                    target: _centroFie,
                    zoom: 17.5,
                    tilt: 52.0,
                    bearing: -18.0,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MapLibreMap(
            initialCameraPosition: const CameraPosition(
              target: _centroFie,
              zoom: 17.5,
              tilt: 52.0,
              bearing: -18.0,
            ),
            styleString: _estiloBaseJson,
            myLocationEnabled: _gpsActivo,
            compassEnabled: false,
            tiltGesturesEnabled: true,
            rotateGesturesEnabled: true,
            onMapCreated: (c) => _controller = c,
            onStyleLoadedCallback: _alCargarEstilo,
            onMapClick: _alTocarMapa,
          ),
          PositionedDirectional(
            top: MediaQuery.paddingOf(context).top + EncabezadoPoli.alto + 12,
            start: 14,
            end: 14,
            child: Column(
              children: [
                Material(
                  elevation: 2,
                  color: colores.surface,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: colores.outlineVariant),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    controller: _busquedaCtrl,
                    focusNode: _busquedaFoco,
                    onChanged: _filtrarBusqueda,
                    decoration: InputDecoration(
                      hintText: 'Buscar aula, lab, baño o edificio FIE...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: colores.primary,
                      ),
                      suffixIcon: _busquedaCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: 'Limpiar búsqueda',
                              onPressed: () {
                                _busquedaCtrl.clear();
                                _filtrarBusqueda('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                if (_resultados.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.only(top: 6),
                    elevation: 2,
                    color: colores.surface,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: ListView.separated(
                        shrinkWrap: true,
                        // Sin esto hereda el alto de la cabecera como margen superior.
                        padding: EdgeInsets.zero,
                        itemCount: _resultados.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (ctx, i) {
                          final r = _resultados[i];
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              r.piso != null
                                  ? Icons.meeting_room_outlined
                                  : Icons.apartment_outlined,
                            ),
                            title: Text(r.nombre),
                            subtitle: Text(r.subtitulo),
                            onTap: () => _irAEspacio(r),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // El Scaffold de la barra inferior ya descuenta el teclado, así que se
          // oculta el panel mientras se busca para no tapar el buscador.
          if (!_busquedaFoco.hasFocus && _resultados.isEmpty)
            PositionedDirectional(
              start: 14,
              end: 14,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Card(
                          margin: EdgeInsets.zero,
                          color: colores.surface,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Text(
                              _pisoActivo == null
                                  ? 'Toca el bloque FIE o elige un piso'
                                  : 'Piso ${_pisoActivo == 0 ? 'PB' : 'P$_pisoActivo'} · Toca un aula',
                              style: tema.textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Card(
                        color: colores.surface,
                        elevation: 2,
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 7,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Pisos FIE',
                                style: tema.textTheme.labelSmall,
                              ),
                              const SizedBox(height: 4),
                              for (final (piso, etiqueta)
                                  in const <(int?, String)>[
                                    (2, 'P2'),
                                    (1, 'P1'),
                                    (0, 'PB'),
                                    (null, 'Ext'),
                                  ])
                                ChoiceChip(
                                  label: Text(etiqueta),
                                  selected: _pisoActivo == piso,
                                  selectedColor: colores.primaryContainer,
                                  onSelected: (_) => _seleccionarPiso(piso),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: ControlesMapa(
                      buscandoUbicacion: _buscandoGps,
                      irAMiUbicacion: _irAMiUbicacion,
                      etiquetaUbicacion: 'Mi ubicación GPS',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
