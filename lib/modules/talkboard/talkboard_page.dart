import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:geo_connect_espoch/models/pictogram.dart';
import 'package:geo_connect_espoch/services/tts_service.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';

/// Cuadrícula de pictogramas que compone una frase y la reproduce con TTS.
class TalkBoardPage extends StatefulWidget {
  const TalkBoardPage({super.key});

  @override
  State<TalkBoardPage> createState() => _TalkBoardPageState();
}

class _TalkBoardPageState extends State<TalkBoardPage> {
  static const String _rutaCatalogo = 'assets/pictograms/pictogramas.json';
  static const String _categoriaTodas = 'todas';

  final TtsService _tts = TtsService();
  final List<Pictograma> _frase = [];

  List<Pictograma> _catalogo = _pictogramasRespaldo;
  String _categoriaSeleccionada = _categoriaTodas;
  bool _catalogoValidado = false;

  // Respaldo inicial si aún no carga o falla la lectura del JSON.
  static const _pictogramasRespaldo = <Pictograma>[
    Pictograma(
      id: 'p01',
      etiqueta: 'Hola',
      categoria: 'saludos',
      asset: 'assets/pictograms/hola.png',
      color: Color(0xFF2196F3),
    ),
    Pictograma(
      id: 'p02',
      etiqueta: 'Gracias',
      categoria: 'saludos',
      asset: 'assets/pictograms/gracias.png',
      color: Color(0xFF4CAF50),
    ),
    Pictograma(
      id: 'p18',
      etiqueta: 'Agua',
      categoria: 'necesidades',
      asset: 'assets/pictograms/agua.png',
      color: Color(0xFF00BCD4),
    ),
    Pictograma(
      id: 'p19',
      etiqueta: 'Comida',
      categoria: 'necesidades',
      asset: 'assets/pictograms/comida.png',
      color: Color(0xFFFF9800),
    ),
    Pictograma(
      id: 'p20',
      etiqueta: 'Baño',
      categoria: 'necesidades',
      asset: 'assets/pictograms/bano.png',
      color: Color(0xFF9C27B0),
    ),
    Pictograma(
      id: 'p24',
      etiqueta: 'Ayuda',
      categoria: 'emergencia',
      asset: 'assets/pictograms/ayuda.png',
      color: Color(0xFFF44336),
    ),
    Pictograma(
      id: 'p28',
      etiqueta: 'Clase',
      categoria: 'campus',
      asset: 'assets/pictograms/clase.png',
      color: Color(0xFF3F51B5),
    ),
    Pictograma(
      id: 'p29',
      etiqueta: 'Biblioteca',
      categoria: 'campus',
      asset: 'assets/pictograms/biblioteca.png',
      color: Color(0xFF009688),
    ),
    Pictograma(
      id: 'p30',
      etiqueta: 'Laboratorio',
      categoria: 'campus',
      asset: 'assets/pictograms/laboratorio.png',
      color: Color(0xFF795548),
    ),
    Pictograma(
      id: 'p08',
      etiqueta: 'Sí',
      categoria: 'respuestas',
      asset: 'assets/pictograms/si.png',
      color: Color(0xFF8BC34A),
    ),
    Pictograma(
      id: 'p09',
      etiqueta: 'No',
      categoria: 'respuestas',
      asset: 'assets/pictograms/no.png',
      color: Color(0xFFE91E63),
    ),
    Pictograma(
      id: 'p22',
      etiqueta: 'Dolor',
      categoria: 'salud',
      asset: 'assets/pictograms/dolor.png',
      color: Color(0xFFFF5722),
    ),
    Pictograma(
      id: 'p46',
      etiqueta: 'Telemática',
      categoria: 'fie',
      asset: 'assets/pictograms/telematica.png',
      color: Color(0xFF00897B),
    ),
    Pictograma(
      id: 'p47',
      etiqueta: 'Lab. de Redes',
      categoria: 'fie',
      asset: 'assets/pictograms/lab_redes.png',
      color: Color(0xFF0277BD),
    ),
  ];

  static const Map<String, String> _nombresCategorias = {
    _categoriaTodas: 'Todas',
    'saludos': 'Saludos',
    'cortesia': 'Cortesía',
    'respuestas': 'Respuestas',
    'estados': 'Estados',
    'comunicacion': 'Comunicación',
    'preguntas': 'Preguntas',
    'acciones': 'Acciones',
    'necesidades': 'Necesidades',
    'salud': 'Salud',
    'emergencia': 'Emergencia',
    'campus': 'Campus',
    'accesibilidad': 'Accesibilidad',
    'transporte': 'Transporte',
    'personas': 'Personas',
    'fie': 'Áreas FIE',
  };

  static const List<String> _frasesRapidas = [
    '¿Dónde está Telemática?',
    'Busco el Lab. de Redes',
    'Necesito ayuda, por favor',
    'No entiendo, repite más despacio',
  ];

  @override
  void initState() {
    super.initState();
    _cargarCatalogo();
  }

  Future<void> _cargarCatalogo() async {
    try {
      final contenido = await rootBundle.loadString(_rutaCatalogo);
      final lista = jsonDecode(contenido) as List<dynamic>;
      final cargados = lista
          .map((item) => Pictograma.fromJson(item as Map<String, dynamic>))
          .toList();
      if (!mounted || cargados.isEmpty) return;
      setState(() {
        _catalogo = cargados;
        _catalogoValidado = true;
      });
    } catch (_) {
      // Mantiene el catálogo de respaldo si el JSON no está disponible.
    }
  }

  List<String> get _categorias {
    final unicas = <String>[_categoriaTodas];
    if (_catalogo.any((p) => p.categoria == 'fie')) {
      unicas.add('fie');
    }
    for (final p in _catalogo) {
      if (!unicas.contains(p.categoria)) {
        unicas.add(p.categoria);
      }
    }
    return unicas;
  }

  List<Pictograma> get _pictogramasFiltrados {
    if (_categoriaSeleccionada == _categoriaTodas) return _catalogo;
    return _catalogo
        .where((p) => p.categoria == _categoriaSeleccionada)
        .toList();
  }

  String _tituloCategoria(String categoria) {
    if (_nombresCategorias.containsKey(categoria)) {
      return _nombresCategorias[categoria]!;
    }
    if (categoria.isEmpty) return categoria;
    return categoria[0].toUpperCase() + categoria.substring(1);
  }

  IconData _iconoDe(Pictograma pictograma) {
    switch (pictograma.id) {
      case 'p01':
      case 'p02':
      case 'p03':
      case 'p06':
      case 'p07':
        return Icons.waving_hand_outlined;
      case 'p04':
        return Icons.wb_sunny_outlined;
      case 'p05':
        return Icons.wb_twilight_outlined;
      case 'p08':
        return Icons.check_circle_outline;
      case 'p09':
        return Icons.cancel_outlined;
      case 'p10':
        return Icons.help_outline;
      case 'p11':
        return Icons.sentiment_satisfied_outlined;
      case 'p12':
        return Icons.sentiment_dissatisfied_outlined;
      case 'p13':
        return Icons.psychology_alt_outlined;
      case 'p14':
        return Icons.replay_outlined;
      case 'p15':
        return Icons.slow_motion_video_outlined;
      case 'p16':
        return Icons.location_searching_outlined;
      case 'p17':
        return Icons.hourglass_empty_outlined;
      case 'p18':
        return Icons.local_drink_outlined;
      case 'p19':
      case 'p31':
        return Icons.restaurant_outlined;
      case 'p20':
        return Icons.wc_outlined;
      case 'p21':
        return Icons.medication_outlined;
      case 'p22':
        return Icons.healing_outlined;
      case 'p23':
        return Icons.local_hospital_outlined;
      case 'p24':
      case 'p25':
        return Icons.front_hand_outlined;
      case 'p26':
        return Icons.call_outlined;
      case 'p27':
        return Icons.security_outlined;
      case 'p28':
      case 'p34':
        return Icons.school_outlined;
      case 'p29':
        return Icons.local_library_outlined;
      case 'p30':
        return Icons.science_outlined;
      case 'p32':
      case 'p33':
      case 'p36':
        return Icons.account_balance_outlined;
      case 'p35':
        return Icons.memory_outlined;
      case 'p37':
        return Icons.door_front_door_outlined;
      case 'p38':
      case 'p41':
        return Icons.accessible_outlined;
      case 'p39':
        return Icons.trending_up_outlined;
      case 'p40':
        return Icons.elevator_outlined;
      case 'p42':
        return Icons.directions_bus_outlined;
      case 'p43':
        return Icons.local_parking_outlined;
      case 'p44':
      case 'p45':
        return Icons.person_outline;
      case 'p46':
        return Icons.hub_outlined;
      case 'p47':
        return Icons.router_outlined;
      case 'p48':
        return Icons.precision_manufacturing_outlined;
      case 'p49':
        return Icons.memory_outlined;
      case 'p50':
        return Icons.code_outlined;
      case 'p51':
        return Icons.palette_outlined;
      case 'p52':
      case 'p53':
        return Icons.dns_outlined;
      case 'p54':
        return Icons.account_balance_outlined;
      case 'p55':
        return Icons.groups_outlined;
      case 'p56':
        return Icons.local_cafe_outlined;
      case 'p57':
        return Icons.theater_comedy_outlined;
      default:
        return Icons.chat_bubble_outline;
    }
  }

  String? _fraseRapidaActiva;

  Future<void> _agregar(Pictograma pictograma) async {
    setState(() {
      _fraseRapidaActiva = null;
      _frase.add(pictograma);
    });
    try {
      await _tts.hablar(pictograma.etiqueta);
    } catch (_) {
      // Ignora si TTS no está disponible en el entorno (p. ej. pruebas).
    }
  }

  Future<void> _usarFraseRapida(String texto) async {
    setState(() {
      _frase.clear();
      _fraseRapidaActiva = texto;
    });
    try {
      await _tts.hablar(texto);
    } catch (_) {}
  }

  void _quitarEn(int indice) {
    if (indice < 0 || indice >= _frase.length) return;
    setState(() => _frase.removeAt(indice));
  }

  void _quitarUltimo() {
    if (_frase.isEmpty) return;
    setState(() => _frase.removeLast());
  }

  void _borrar() {
    setState(() {
      _frase.clear();
      _fraseRapidaActiva = null;
    });
  }

  Future<void> _detener() async {
    try {
      await _tts.detener();
    } catch (_) {}
  }

  Future<void> _reproducir() async {
    final texto =
        _fraseRapidaActiva ??
        (_frase.isEmpty ? '' : _frase.map((p) => p.etiqueta).join(' '));
    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero elige un pictograma')),
      );
      return;
    }
    try {
      await _tts.hablar(texto);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo reproducir la voz')),
      );
    }
  }

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // Proporción real del texto (incluye la escala no lineal de Android 14+).
    final escala = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      3.0,
    );
    final tieneContenido = _frase.isNotEmpty || _fraseRapidaActiva != null;
    final textoFrase =
        _fraseRapidaActiva ??
        (_frase.isEmpty
            ? 'Toca los pictogramas para formar una frase'
            : _frase.map((p) => p.etiqueta).join(' '));
    final mencionaLugarFie =
        _frase.any((p) => p.categoria == 'fie' || p.categoria == 'campus') ||
        (_fraseRapidaActiva?.contains('Telemática') ?? false) ||
        (_fraseRapidaActiva?.contains('Redes') ?? false);
    final filtrados = _pictogramasFiltrados;

    return Scaffold(
      appBar: EncabezadoPoli(
        titulo: 'TalkBoard Connect',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver al mapa',
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        acciones: [
          IconButton(
            icon: const Icon(Icons.mic_none_rounded),
            tooltip: 'Voz a texto',
            onPressed: () => context.push('/voice'),
          ),
        ],
      ),
      // Todo desplaza junto: con texto grande la parte superior no cabe fija.
      body: ListView(
        children: [
          Container(
            width: double.infinity,
            color: tema.colorScheme.tertiaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: tema.colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _catalogoValidado
                        ? 'Catálogo de ${_catalogo.length} pictogramas. Imágenes PNG pendientes de validación.'
                        : 'Iconos de apoyo para comunicarse. Catálogo pendiente de validar.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            color: tema.colorScheme.primaryContainer,
            child: Semantics(
              label: 'Frase actual: $textoFrase',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(textoFrase, style: tema.textTheme.titleLarge),
                    if (_frase.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < _frase.length; i++)
                            InputChip(
                              avatar: Icon(_iconoDe(_frase[i]), size: 18),
                              label: Text(_frase[i].etiqueta),
                              deleteButtonTooltipMessage:
                                  'Quitar ${_frase[i].etiqueta}',
                              onDeleted: () => _quitarEn(i),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _reproducir,
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Reproducir'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                ),
                OutlinedButton.icon(
                  onPressed: tieneContenido ? _detener : null,
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Detener'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _frase.isEmpty ? null : _quitarUltimo,
                  icon: const Icon(Icons.backspace_outlined),
                  label: const Text('Último'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: tieneContenido ? _borrar : null,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Borrar'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
                if (mencionaLugarFie)
                  FilledButton.tonalIcon(
                    onPressed: () => context.push('/map25d'),
                    icon: const Icon(Icons.layers_outlined),
                    label: const Text('Mapa 2.5D'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 48 * escala,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _frasesRapidas.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final frase = _frasesRapidas[index];
                return ActionChip(
                  avatar: const Icon(Icons.bolt_outlined, size: 16),
                  label: Text(frase),
                  onPressed: () => _usarFraseRapida(frase),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 48 * escala,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categorias.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final categoria = _categorias[index];
                final seleccionada = categoria == _categoriaSeleccionada;
                return ChoiceChip(
                  label: Text(_tituloCategoria(categoria)),
                  selected: seleccionada,
                  onSelected: (_) {
                    setState(() => _categoriaSeleccionada = categoria);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: escala > 1.3 ? 2 : 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: filtrados.length,
            itemBuilder: (context, index) {
              final pictograma = filtrados[index];
              final colorTexto =
                  ThemeData.estimateBrightnessForColor(pictograma.color) ==
                      Brightness.light
                  ? Colors.black87
                  : Colors.white;

              return Semantics(
                button: true,
                label: 'Agregar ${pictograma.etiqueta}',
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pictograma.color,
                    foregroundColor: colorTexto,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _agregar(pictograma),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        pictograma.asset,
                        width: 34,
                        height: 34,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) =>
                            Icon(_iconoDe(pictograma), size: 32),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        pictograma.etiqueta,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
