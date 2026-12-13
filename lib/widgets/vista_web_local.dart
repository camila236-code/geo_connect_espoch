import 'package:geo_connect_espoch/services/servidor_assets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Vista web que abre una página de `assets/visor3d/` servida por
/// [ServidorAssets]. Los mensajes de la página llegan por el canal `Geo`.
class VistaWebLocal extends StatefulWidget {
  const VistaWebLocal({
    super.key,
    required this.ruta,
    required this.descripcion,
    this.alRecibirMensaje,
    this.alCrear,
  });

  /// Ruta relativa al servidor, con su consulta (por ejemplo
  /// `assets/visor3d/visor.html?modelo=…`).
  final String ruta;

  /// Texto para lectores de pantalla.
  final String descripcion;

  final void Function(String mensaje)? alRecibirMensaje;

  /// Recibe el controlador para enviar órdenes a la página con `runJavaScript`.
  final void Function(WebViewController controlador)? alCrear;

  @override
  State<VistaWebLocal> createState() => _VistaWebLocalState();
}

class _VistaWebLocalState extends State<VistaWebLocal> {
  ServidorAssets? _servidor;
  WebViewController? _web;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _abrir();
  }

  Future<void> _abrir() async {
    try {
      final servidor = await ServidorAssets.iniciar();
      if (!mounted) {
        await servidor.cerrar();
        return;
      }
      final web = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..addJavaScriptChannel(
          'Geo',
          onMessageReceived: (m) => widget.alRecibirMensaje?.call(m.message),
        )
        ..loadRequest(servidor.base.resolve(widget.ruta));
      widget.alCrear?.call(web);
      setState(() {
        _servidor = servidor;
        _web = web;
      });
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  void dispose() {
    _servidor?.cerrar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch ((_web, _error)) {
    (_, true) => const Center(child: Text('No se pudo abrir la vista 3D.')),
    (final WebViewController web, _) => Semantics(
      label: widget.descripcion,
      child: WebViewWidget(controller: web),
    ),
    _ => const Center(child: CircularProgressIndicator()),
  };
}
