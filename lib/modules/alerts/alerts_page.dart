import 'package:geo_connect_espoch/services/alerta_service.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Solicitud de ayuda con ubicación, confirmación y cola offline.
class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final AlertaService _servicio = AlertaService();
  final TextEditingController _motivo = TextEditingController();
  bool _confirmado = false;
  bool _enviando = false;
  String? _estado;
  int _pendientes = 0;

  @override
  void initState() {
    super.initState();
    _actualizarPendientes();
  }

  Future<void> _actualizarPendientes() async {
    await _servicio.inicializar();
    if (!mounted) return;
    setState(() => _pendientes = _servicio.pendientes);
  }

  Future<void> _enviar() async {
    if (!_confirmado) {
      _avisar('Confirma que necesitas ayuda antes de enviar.');
      return;
    }
    if (_motivo.text.trim().isEmpty) {
      _avisar('Escribe un motivo breve.');
      return;
    }

    setState(() {
      _enviando = true;
      _estado = null;
    });

    try {
      final posicion = await _servicio.ubicacionActual();
      final resultado = await _servicio.enviar(
        motivo: _motivo.text.trim(),
        latitud: posicion?.latitude,
        longitud: posicion?.longitude,
      );
      if (!mounted) return;
      setState(() {
        _estado = resultado == 'enviada'
            ? 'Alerta enviada. Tu contacto autorizado fue notificado.'
            : posicion == null
                ? 'Alerta guardada en cola (sin ubicación). Se enviará al volver la red.'
                : 'Sin red. La alerta quedó en cola y se enviará después.';
        _pendientes = _servicio.pendientes;
        _confirmado = false;
        _motivo.clear();
      });
    } catch (_) {
      _avisar('No se pudo enviar la alerta. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _reenviar() async {
    setState(() => _enviando = true);
    final cantidad = await _servicio.reenviarPendientes();
    if (!mounted) return;
    setState(() {
      _enviando = false;
      _pendientes = _servicio.pendientes;
      _estado = cantidad > 0
          ? 'Se reenviaron $cantidad alertas pendientes.'
          : 'No hay alertas pendientes o todavía no hay red.';
    });
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver al menú',
          onPressed: () => context.go('/home'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Semantics(
            header: true,
            child: Text(
              'Solicitar ayuda',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Cuéntanos brevemente qué te pasa. Tu ubicación se adjuntará si está disponible.'),
          const SizedBox(height: 20),
          TextField(
            controller: _motivo,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Motivo',
              border: OutlineInputBorder(),
              hintText: 'Ejemplo: necesito ayuda para llegar a clase',
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            label: 'Confirmo que necesito ayuda',
            child: CheckboxListTile(
              title: const Text('Confirmo que necesito ayuda'),
              value: _confirmado,
              onChanged: (valor) =>
                  setState(() => _confirmado = valor ?? false),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _enviando ? null : _enviar,
              icon: _enviando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send),
              label: const Text('Enviar alerta'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (_estado != null)
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Semantics(
                  liveRegion: true,
                  child: Text(_estado!),
                ),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alertas en cola: $_pendientes',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _enviando || _pendientes == 0 ? null : _reenviar,
                    icon: const Icon(Icons.sync),
                    label: const Text('Reintentar envío'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
