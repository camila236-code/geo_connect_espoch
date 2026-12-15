import 'package:geo_connect_espoch/modules/geo/aulas_registradas.dart';

import 'dart:convert';

import 'zonas_fie.dart';
import 'guia_ruta.dart';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:geo_connect_espoch/modules/geo/modelos_3d.dart';
import 'package:geo_connect_espoch/services/etiquetas_salas.dart';
import 'package:geo_connect_espoch/widgets/vista_web_local.dart';
import 'package:geo_connect_espoch/widgets/controles_mapa.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';
import 'package:geo_connect_espoch/widgets/ficha_mapa.dart';
import 'package:geo_connect_espoch/widgets/menu_pisos.dart';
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
    required this.edificioId,
    this.piso,
  });

  final String id;
  final String edificioId;
  final String nombre;
  final String categoria;
  final String subtitulo;
  final double lat;
  final double lon;
  final int? piso;
}

/// Mapa 3D del campus ESPOCH: extrusiones, modelos de los edificios, pisos de
/// la FIE, búsqueda y GPS. El mapa es la página assets/visor3d/campus3d.html.
class Campus3dPage extends StatefulWidget {
  const Campus3dPage({super.key, this.destino});
  final String? destino;

  @override
  State<Campus3dPage> createState() => _Campus3dPageState();
}

class _Campus3dPageState extends State<Campus3dPage> {
  late final _etiquetasRemotas = const EtiquetasSalas().cargar();
  late final _aulas = cargarAulasRegistradas(_etiquetasRemotas);
  WebViewController? _web;

  /// Envía una orden a la página del mapa (`window.geo` en campus3d.html).
  Future<void> _js(String orden) async => _web?.runJavaScript(orden);

  final TextEditingController _busquedaCtrl = TextEditingController();

  Map<String, dynamic>? _campusGeoJson;
  List<_EspacioBuscable> _indiceBusqueda = [];
  List<_EspacioBuscable> _resultados = [];
  Map<String, EtiquetaSala> _etiquetas = {};

  /// `null` = vista exterior; `0/1/2` = PB/P1/P2 de la FIE.
  int? _pisoActivo;
  bool _buscandoGps = false;
  EtiquetaSala? _destino, _salida;
  Map<String, dynamic>? _ruta;
  bool _marcando = false;
  bool _listo = false;
  int _solicitud = 0;

  Map<String, Object> _lugar(EtiquetaSala sala) {
    final centro = modelosPorEdificio[sala.edificio]!.posicion!;
    return {
      'id': sala.id,
      'edificio': sala.edificio,
      'piso': sala.piso,
      'lon': centro.lon,
      'lat': centro.lat,
    };
  }

  void _cancelarRuta() {
    _solicitud++;
    setState(() {
      _destino = null;
      _salida = null;
      _ruta = null;
      _marcando = false;
    });
    _js('window.geo?.borrarRuta()');
  }

  Future<void> _comoLlegar(EtiquetaSala sala) async {
    FocusScope.of(context).unfocus();
    final origen = await elegirSalida(context, sala, _etiquetas.values);
    if (!mounted || origen == null) return;
    _cancelarRuta();
    setState(() {
      _destino = sala;
      _resultados = [];
      _busquedaCtrl.text = sala.nombre;
      _marcando = origen == OrigenRuta.mapa;
      if (origen is EtiquetaSala) _salida = origen;
    });
    if (!_listo) {
      _avisar('El mapa todavía se está cargando. Inténtalo de nuevo.');
      _cancelarRuta();
    } else if (_marcando) {
      await _seleccionarPiso(null, animarCamara: false);
      if (_marcando) await _js('geo.elegirOrigen()');
    } else if (origen is EtiquetaSala) {
      await _trazar(_lugar(origen));
    } else {
      await _irAMiUbicacion(paraRuta: true);
    }
  }

  Future<void> _trazar(Object origen) async {
    final sala = _destino;
    if (sala == null) return;
    setState(() {
      _marcando = false;
      _pisoActivo = sala.piso;
    });
    await _js('geo.ruta(${jsonEncode(origen)},${jsonEncode(_lugar(sala))})');
  }

  @override
  void initState() {
    super.initState();
    _cargarGeoJsonLocal();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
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
    if (!mounted) return;
    final locales = await catalogoFie({});
    if (!mounted) return;
    _etiquetas = {for (final s in locales) s.id: s};
    _actualizarIndice(campus, fie);
    if (_busquedaCtrl.text.isNotEmpty) _filtrarBusqueda(_busquedaCtrl.text);
    final etiquetas = await _aulas;
    if (!mounted) return;
    _etiquetas = {for (final s in etiquetas) s.id: s};
    _actualizarIndice(campus, fie);
    if (_busquedaCtrl.text.isNotEmpty && _busquedaCtrl.selection.isValid) {
      _filtrarBusqueda(_busquedaCtrl.text);
    }
  }

  String? _nombreSala(Map<String, dynamic> datos) {
    final sala = _etiquetas[datos['id']];
    if (sala == null ||
        sala.edificio != datos['building_id'] ||
        sala.piso != datos['floor']) {
      return null;
    }
    return sala.nombre;
  }

  void _actualizarIndice(
    Map<String, dynamic> campus,
    Map<String, dynamic> fie,
  ) {
    final indice = <_EspacioBuscable>[];
    final interiores = <String>{};
    for (final ft in (fie['features'] as List<dynamic>)) {
      final p = ft['properties'] as Map<String, dynamic>;
      interiores.add(p['id'] as String);
      final etiqueta = _nombreSala(p);
      final nombre = etiqueta ?? p['name'] as String;
      if (etiqueta == null && nombre.startsWith('Espacio ')) continue;
      indice.add(
        _EspacioBuscable(
          id: p['id'] as String,
          nombre: nombre,
          categoria: p['category'] as String,
          subtitulo: 'FIE · ${p['floor_label']} (${p['imr_code']})',
          lat: (p['centroid_lat'] as num).toDouble(),
          lon: (p['centroid_lon'] as num).toDouble(),
          edificioId: p['building_id'] as String,
          piso: p['floor'] as int,
        ),
      );
    }

    for (final ft in (campus['features'] as List<dynamic>)) {
      final p = ft['properties'] as Map<String, dynamic>;
      final nombre = modelosPorEdificio[p['id']]?.nombre ?? p['name'] as String;
      final geom = ft['geometry'] as Map<String, dynamic>;
      final centro =
          modelosPorEdificio[p['id']]?.posicion ?? colocacionDeHuella(geom);
      if (centro == null) continue;
      final imr = p['imr_code'] as String?;
      indice.add(
        _EspacioBuscable(
          id: p['id'] as String,
          nombre: nombre,
          categoria: (p['is_fie'] == true) ? 'fie' : 'edificio',
          subtitulo: imr != null ? 'Campus ESPOCH · $imr' : 'Campus ESPOCH',
          lat: centro.lat,
          lon: centro.lon,
          edificioId: p['id'] as String,
        ),
      );
    }

    for (final entry in modelosPorEdificio.entries) {
      final punto = entry.value.posicion;
      if (punto == null || indice.any((item) => item.id == entry.key)) continue;
      indice.add(
        _EspacioBuscable(
          id: entry.key,
          edificioId: entry.key,
          nombre: entry.value.nombre,
          categoria: 'edificio',
          subtitulo: 'Campus ESPOCH',
          lat: punto.lat,
          lon: punto.lon,
        ),
      );
    }

    // El visor convierte los centros locales de las zonas a coordenadas del campus.
    final edificios = {
      for (final item in indice)
        if (item.piso == null) item.id: item,
    };
    for (final sala in _etiquetas.values) {
      final edificio = edificios[sala.edificio];
      if (interiores.contains(sala.id) || edificio == null) continue;
      indice.add(
        _EspacioBuscable(
          id: sala.id,
          edificioId: sala.edificio,
          nombre: sala.nombre,
          subtitulo:
              '${edificio.nombre} · Planta ${sala.piso} · Ubicación del edificio',
          categoria: 'sala',
          piso: sala.piso,
          lat: edificio.lat,
          lon: edificio.lon,
        ),
      );
    }
    setState(() {
      _campusGeoJson = campus;
      _indiceBusqueda = indice;
    });
  }

  Future<void> _seleccionarPiso(int? piso, {bool animarCamara = true}) async {
    setState(() => _pisoActivo = piso);
    await _js('geo.piso(${piso ?? 'null'})');
    if (animarCamara && piso != null) {
      await _js('geo.irA(-1.65550, -78.67623, 18.8)');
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
    if (_destino != null) _cancelarRuta();
    FocusScope.of(context).unfocus();
    setState(() {
      _resultados = [];
      _busquedaCtrl.text = item.nombre;
    });

    if (item.piso != null) {
      await _seleccionarPiso(item.piso, animarCamara: false);
    }
    await _js(
      'geo.irA(${item.lat}, ${item.lon}, ${item.piso != null ? 19.8 : 18.2})',
    );

    if (!mounted) return;
    _mostrarFicha(
      titulo: item.nombre,
      subtitulo: item.subtitulo,
      categoria: item.categoria,
      lat: item.lat,
      lon: item.lon,
      edificioId: item.edificioId,
      zona: item.id,
      esEdificio: item.id == item.edificioId,
    );
  }

  /// Posición de cada modelo según la huella de su edificio en el GeoJSON.
  List<Map<String, Object>> _modelosEnCampus() {
    final huellas = {
      for (final ft in (_campusGeoJson?['features'] as List<dynamic>? ?? []))
        ft['properties']['id'] as String:
            ft['geometry'] as Map<String, dynamic>,
    };
    return [
      for (final MapEntry(key: id, value: modelo) in modelosPorEdificio.entries)
        if (modelo.posicion ??
                switch (huellas[id]) {
                  final g? => colocacionDeHuella(g),
                  null => null,
                }
            case final c?)
          {
            'id': id,
            'archivo': modelo.archivo,
            'lat': c.lat,
            'lon': c.lon,
            'rotacion': modelo.rotacion,
          },
    ];
  }

  Future<void> _alTocarMapa(String mensaje) async {
    final props = jsonDecode(mensaje) as Map<String, dynamic>;
    if (props['ruta'] != null) {
      switch (props['ruta']) {
        case 'listo':
          _listo = true;
          if (widget.destino != null) {
            final salas = await _aulas;
            if (!mounted) return;
            for (final sala in salas) {
              if (sala.id == widget.destino) {
                await _comoLlegar(sala);
                break;
              }
            }
          }
        case 'origen':
          if (_marcando) await _trazar(props['punto']);
        case 'lista':
          if (_destino != null) setState(() => _ruta = props);
        case 'error':
          _cancelarRuta();
          _avisar(props['mensaje']);
      }
      return;
    }
    final nombre =
        modelosPorEdificio[props['id']]?.nombre ??
        (props['name'] as String?) ??
        'Edificio ESPOCH';

    final imr = props['imr_code'] as String?;
    final subtitulo = imr != null ? 'Campus ESPOCH · $imr' : 'Campus ESPOCH';

    _mostrarFicha(
      titulo: nombre,
      subtitulo: subtitulo,
      categoria: props['is_fie'] == true ? 'fie' : 'edificio',
      lat: (props['lat'] as num).toDouble(),
      lon: (props['lon'] as num).toDouble(),
      esEdificio: true,
      edificioId: props['id'] as String?,
    );
  }

  void _mostrarFicha({
    required String titulo,
    required String subtitulo,
    required String categoria,
    required double lat,
    required double lon,
    String? edificioId,
    String? zona,
    bool esEdificio = false,
  }) {
    final tieneModelo = modelosPorEdificio.containsKey(edificioId);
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
        if (tieneModelo && !esEdificio && _etiquetas[zona] != null)
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(contextoFicha);
              _comoLlegar(_etiquetas[zona]!);
            },
            icon: const Icon(Icons.directions_walk),
            label: const Text('Cómo llegar'),
          ),
        if (tieneModelo && edificioId != null && esEdificio)
          AulasRegistradas(
            edificio: edificioId,
            aulas: _aulas,
            alTrazar: _comoLlegar,
          ),
        if (tieneModelo) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(contextoFicha).pop();
              context.push(
                Uri(
                  path: '/modelo3d/$edificioId',
                  queryParameters: !esEdificio && zona != null
                      ? {'zona': zona}
                      : null,
                ).toString(),
              );
            },
            icon: const Icon(Icons.view_in_ar_rounded),
            label: const Text('Ver modelo 3D'),
          ),
        ],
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

  Future<void> _irAMiUbicacion({bool paraRuta = false}) async {
    final solicitud = _solicitud;
    var localizada = false;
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
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!mounted || solicitud != _solicitud) return;
      if (paraRuta) {
        await _trazar([pos.longitude, pos.latitude]);
        localizada = true;
        return;
      }
      await _js('geo.ubicacion(${pos.latitude}, ${pos.longitude})');
    } catch (_) {
      _avisar('No se pudo obtener la ubicación GPS.');
    } finally {
      if (mounted && paraRuta && !localizada && solicitud == _solicitud) {
        _cancelarRuta();
      }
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
        titulo: 'Campus ESPOCH 3D',
        acciones: [
          IconButton(
            icon: const Icon(Icons.center_focus_strong),
            tooltip: 'Vista general FIE',
            onPressed: () {
              if (_destino != null) _cancelarRuta();
              _seleccionarPiso(null, animarCamara: false);
              _js('geo.irA(-1.65555, -78.67625, 17.5)');
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (_, espacio) => Stack(
          children: [
            if (_campusGeoJson == null)
              const Center(child: CircularProgressIndicator())
            else
              VistaWebLocal(
                ruta:
                    'assets/visor3d/campus3d.html?modelos='
                    '${Uri.encodeQueryComponent(jsonEncode(_modelosEnCampus()))}'
                    '&ocultos='
                    '${Uri.encodeQueryComponent(jsonEncode(edificiosOcultosEnCampus3d.toList()))}',
                descripcion:
                    'Mapa 3D del campus con los edificios modelados. '
                    'Toca un edificio para ver su ficha.',
                alRecibirMensaje: _alTocarMapa,
                alCrear: (web) => _web = web,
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
            // Con el teclado abierto la barra inferior achica el mapa: el panel se
            // oculta si no cabe, para no tapar el buscador ni los resultados.
            if (_destino case final EtiquetaSala sala)
              Positioned(
                left: 10,
                right: 10,
                bottom: 8,
                child: SafeArea(
                  top: false,
                  child: Card(
                    elevation: 5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          dense: true,
                          title: Text(
                            _marcando
                                ? 'Toca el punto de partida'
                                : sala.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            _marcando
                                ? 'Destino · ${sala.nombre}'
                                : _ruta == null
                                ? 'Buscando la ruta…'
                                : '${_ruta!['mismo'] == true ? 'Mismo edificio' : '≈ ${_ruta!['metros']} m'} · ${descripcionSala(sala)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: 'Cerrar ruta',
                            icon: const Icon(Icons.close),
                            onPressed: _cancelarRuta,
                          ),
                        ),
                        if (_ruta != null) ...[
                          Text(
                            'Azul · caminos    Naranja · aproximación',
                            style: tema.textTheme.bodySmall,
                          ),
                          Wrap(
                            alignment: WrapAlignment.spaceEvenly,
                            spacing: 8,
                            children: [
                              TextButton(
                                onPressed: () => _comoLlegar(sala),
                                child: const Text('Origen'),
                              ),
                              TextButton(
                                onPressed: () => mostrarPasos(
                                  context,
                                  sala,
                                  _ruta!,
                                  _salida,
                                ),
                                child: const Text('Pasos'),
                              ),
                              FilledButton(
                                onPressed: () => context.push(
                                  '/modelo3d/${sala.edificio}?zona=${Uri.encodeQueryComponent(sala.id)}',
                                ),
                                child: const Text('Ver aula'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              )
            else if (espacio.maxHeight > 600 && _resultados.isEmpty)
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
                                    ? 'Toca un edificio o elige un piso'
                                    : 'Piso ${_pisoActivo == 0 ? 'PB' : 'P$_pisoActivo'} · Toca un edificio',
                                style: tema.textTheme.bodySmall,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            MenuPisos(
                              pisoActivo: _pisoActivo,
                              alSeleccionar: _seleccionarPiso,
                            ),
                            const SizedBox(height: 8),
                            BotonesZoom(
                              alAcercar: () => _js('geo.zoom(1)'),
                              alAlejar: () => _js('geo.zoom(-1)'),
                            ),
                          ],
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
      ),
    );
  }
}
