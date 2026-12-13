import 'package:geo_connect_espoch/services/tts_service.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';

/// Estados visibles del dictado. Cada uno tiene texto, icono y color propios
/// para que la interfaz comunique qué está pasando sin depender solo del audio.
enum _EstadoDictado {
  iniciando,
  listo,
  escuchando,
  transcribiendo,
  sinPermiso,
  error,
}

/// Módulo "Voz a texto": dictado en español (es-ES), transcripción editable en
/// tiempo real y reproducción con el [TtsService] compartido del proyecto.
class VoicePage extends StatefulWidget {
  const VoicePage({super.key});

  @override
  State<VoicePage> createState() => _VoicePageState();
}

class _VoicePageState extends State<VoicePage> {
  final SpeechToText _stt = SpeechToText();
  final TtsService _tts = TtsService();
  final TextEditingController _controller = TextEditingController();

  _EstadoDictado _estado = _EstadoDictado.iniciando;
  bool _disponible = false;
  bool _escuchando = false;

  /// Texto que ya existía en el campo cuando se inició el dictado. Se conserva
  /// como prefijo para no borrar lo que la persona escribió a mano.
  String _prefijo = '';
  String _mensajeError = '';

  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  @override
  void dispose() {
    _stt.cancel();
    _tts.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _inicializar() async {
    final ok = await _stt.initialize(
      onError: _alError,
      onStatus: _alEstado,
    );
    if (!mounted) return;
    setState(() {
      _disponible = ok;
      _estado = ok ? _EstadoDictado.listo : _EstadoDictado.sinPermiso;
    });
    if (!ok) {
      _avisarPermiso();
    }
  }

  void _alEstado(String estado) {
    if (!mounted) return;
    setState(() {
      switch (estado) {
        case SpeechToText.listeningStatus:
          _escuchando = true;
          _estado = _EstadoDictado.escuchando;
        case SpeechToText.doneStatus:
          _escuchando = false;
          _estado = _EstadoDictado.listo;
        case SpeechToText.notListeningStatus:
          if (_estado == _EstadoDictado.escuchando) {
            // El micrófono se cerró: esperamos el resultado final.
            _estado = _EstadoDictado.transcribiendo;
          }
          _escuchando = false;
      }
    });
  }

  void _alError(SpeechRecognitionError error) {
    final codigo = error.errorMsg;
    final permanente = error.permanent;
    if (!mounted) return;
    setState(() {
      _escuchando = false;
      _mensajeError = _traducirError(codigo);
      _estado = codigo == 'error_permission'
          ? _EstadoDictado.sinPermiso
          : _EstadoDictado.error;
    });
    if (codigo == 'error_permission') {
      _avisarPermiso();
    } else if (permanente) {
      _mostrarSnack('$_mensajeError. Puedes seguir editando el texto a mano.');
    }
  }

  String _traducirError(String codigo) {
    switch (codigo) {
      case 'error_permission':
        return 'Permiso de micrófono denegado';
      case 'error_no_match':
        return 'No se entendió lo que dijiste';
      case 'error_network':
      case 'error_network_timeout':
      case 'error_server':
      case 'error_server_disconnected':
      case 'error_too_many_requests':
        return 'Sin conexión con el servicio de voz';
      case 'error_busy':
        return 'El micrófono está ocupado por otra aplicación';
      case 'error_speech_timeout':
        return 'No se detectó voz';
      case 'error_language_not_supported':
      case 'error_language_unavailable':
        return 'El idioma español no está disponible en este equipo';
      case 'error_audio_error':
        return 'Error de audio del micrófono';
      default:
        return 'No se pudo reconocer la voz';
    }
  }

  Future<void> _iniciarEscucha() async {
    if (_escuchando) return;
    if (!_disponible) {
      await _inicializar();
      if (!_disponible) return;
    }
    // Evita que el altavoz se retroalimente con el micrófono.
    await _tts.detener();
    _prefijo = _controller.text.trimRight();
    if (_prefijo.isNotEmpty) _prefijo = '$_prefijo ';
    try {
      await _stt.listen(
        onResult: (resultado) {
          if (!mounted) return;
          final texto = '$_prefijo${resultado.recognizedWords}'.trimLeft();
          setState(() {
            _controller.value = TextEditingValue(
              text: texto,
              selection: TextSelection.collapsed(offset: texto.length),
            );
            _escuchando = !resultado.finalResult;
            _estado = resultado.finalResult
                ? _EstadoDictado.listo
                : _EstadoDictado.escuchando;
          });
        },
        listenOptions: SpeechListenOptions(
          localeId: 'es-ES',
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
      if (!mounted) return;
      setState(() => _estado = _EstadoDictado.escuchando);
    } catch (_) {
      if (!mounted) return;
      setState(() => _estado = _EstadoDictado.error);
      _mostrarSnack('No se pudo iniciar el dictado. Revisa el micrófono.');
    }
  }

  Future<void> _detenerEscucha() async {
    if (!_escuchando) return;
    setState(() => _estado = _EstadoDictado.transcribiendo);
    await _stt.stop();
  }

  Future<void> _reproducir() async {
    final texto = _controller.text.trim();
    if (texto.isEmpty) {
      _mostrarSnack('Escribe o dicta algo antes de reproducir.');
      return;
    }
    try {
      await _tts.hablar(texto);
    } catch (_) {
      if (!mounted) return;
      _mostrarSnack('No se pudo reproducir la voz.');
    }
  }

  Future<void> _limpiar() async {
    if (_escuchando) await _stt.cancel();
    if (!mounted) return;
    setState(() {
      _controller.clear();
      _escuchando = false;
      _prefijo = '';
      _estado = _disponible ? _EstadoDictado.listo : _EstadoDictado.sinPermiso;
    });
  }

  void _mostrarSnack(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  /// Aviso accesible cuando falta el permiso RECORD_AUDIO, con acceso directo a
  /// Configuración mediante go_router.
  void _avisarPermiso() {
    if (!mounted) return;
    final router = GoRouter.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Sin permiso de micrófono. Actívalo en Configuración para dictar.',
          ),
          duration: const Duration(seconds: 10),
          action: SnackBarAction(
            label: 'Configuración',
            onPressed: () => router.push('/settings'),
          ),
        ),
      );
  }

  String get _textoEstado {
    switch (_estado) {
      case _EstadoDictado.iniciando:
        return 'Preparando micrófono…';
      case _EstadoDictado.listo:
        return 'Listo para dictar';
      case _EstadoDictado.escuchando:
        return 'Escuchando… habla ahora';
      case _EstadoDictado.transcribiendo:
        return 'Transcribiendo…';
      case _EstadoDictado.sinPermiso:
        return 'Sin permiso de micrófono';
      case _EstadoDictado.error:
        return _mensajeError.isEmpty ? 'Ocurrió un error' : _mensajeError;
    }
  }

  IconData get _iconoEstado {
    switch (_estado) {
      case _EstadoDictado.iniciando:
        return Icons.hourglass_empty_rounded;
      case _EstadoDictado.listo:
        return Icons.mic_none_rounded;
      case _EstadoDictado.escuchando:
        return Icons.graphic_eq_rounded;
      case _EstadoDictado.transcribiendo:
        return Icons.sync_rounded;
      case _EstadoDictado.sinPermiso:
        return Icons.mic_off_rounded;
      case _EstadoDictado.error:
        return Icons.error_outline_rounded;
    }
  }

  Color _colorEstado(ColorScheme scheme) {
    switch (_estado) {
      case _EstadoDictado.escuchando:
        return scheme.error;
      case _EstadoDictado.transcribiendo:
        return const Color(0xFFEF6C00);
      case _EstadoDictado.sinPermiso:
      case _EstadoDictado.error:
        return scheme.error;
      case _EstadoDictado.iniciando:
        return scheme.outline;
      case _EstadoDictado.listo:
        return scheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colorEstado = _colorEstado(tema.colorScheme);

    return Scaffold(
      appBar: EncabezadoPoli(
        titulo: 'Voz a texto',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver a TalkBoard',
          onPressed: () => context.canPop() ? context.pop() : context.go('/talkboard'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Semantics(
              header: true,
              child: Text(
                'Dicta y convierte tu voz en texto',
                style: tema.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 16),

            // Estado visible + anunciado por el lector de pantalla.
            Semantics(
              liveRegion: true,
              label: 'Estado del dictado: $_textoEstado',
              child: ExcludeSemantics(
                child: Card(
                  color: colorEstado.withValues(alpha: 0.12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(_iconoEstado, color: colorEstado, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _textoEstado,
                            style: tema.textTheme.titleMedium?.copyWith(
                              color: colorEstado,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Campo editable con la transcripción en tiempo real.
            Semantics(
              label: 'Transcripción editable',
              child: TextField(
                controller: _controller,
                minLines: 4,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Transcripción',
                  hintText: 'Tu voz aparecerá aquí; también puedes escribir.',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Botón grande de micrófono (≥ 80 dp de alto).
            Semantics(
              button: true,
              toggled: _escuchando,
              label: _escuchando ? 'Detener dictado' : 'Iniciar dictado',
              hint: _escuchando
                  ? 'Doble toque para dejar de escuchar'
                  : 'Doble toque para empezar a hablar',
              child: SizedBox(
                height: 80,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _escuchando ? _detenerEscucha : _iniciarEscucha,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        _escuchando ? tema.colorScheme.error : null,
                    foregroundColor:
                        _escuchando ? tema.colorScheme.onError : null,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: Icon(
                    _escuchando ? Icons.stop_rounded : Icons.mic_rounded,
                    size: 32,
                  ),
                  label: Text(
                    _escuchando ? 'Detener dictado' : 'Iniciar dictado',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Reproducir el texto con voz',
                    child: SizedBox(
                      height: 56,
                      child: FilledButton.tonalIcon(
                        onPressed: _reproducir,
                        icon: const Icon(Icons.volume_up_rounded),
                        label: const Text('Reproducir'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  button: true,
                  label: 'Limpiar la transcripción',
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: _limpiar,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Limpiar'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Aviso persistente cuando falta el permiso (más accesible que un
            // SnackBar temporal, que TalkBack puede no alcanzar a leer).
            if (_estado == _EstadoDictado.sinPermiso)
              Card(
                color: tema.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Micrófono desactivado',
                        style: tema.textTheme.titleMedium?.copyWith(
                          color: tema.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Para dictar, permite el acceso al micrófono en Configuración.',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: tema.colorScheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => context.push('/settings'),
                        icon: const Icon(Icons.settings_rounded),
                        label: const Text('Abrir Configuración'),
                      ),
                    ],
                  ),
                ),
              ),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'El dictado usa el reconocimiento de voz del sistema en español '
                  '(es-ES) y puede necesitar conexión a internet. El texto se '
                  'queda en este campo y solo se envía al altavoz cuando pulsas '
                  'Reproducir.',
                  style: tema.textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
