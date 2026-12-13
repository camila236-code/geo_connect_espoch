import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PortalPage extends StatefulWidget {
  const PortalPage({super.key, required this.titulo, required this.url});

  final String titulo;
  final Uri url;

  static bool permiteNavegacion(Uri url) =>
      url.scheme == 'https' &&
      url.userInfo.isEmpty &&
      url.port == 443 &&
      (url.host == 'espoch.edu.ec' ||
          url.host.endsWith('.espoch.edu.ec') ||
          url.host == 'login.microsoftonline.com' ||
          url.host == 'login.live.com');

  @override
  State<PortalPage> createState() => _PortalPageState();
}

class _PortalPageState extends State<PortalPage> {
  WebViewController? _web;
  late Uri _pagina = widget.url;
  bool _cargando = true;
  bool _puedeVolver = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance != null) {
      _web = WebViewController();
      _configurar();
    }
  }

  Future<void> _configurar() async {
    final web = _web!;
    try {
      await web.setJavaScriptMode(JavaScriptMode.unrestricted);
      await web.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (solicitud) {
            final url = Uri.tryParse(solicitud.url);
            if (!solicitud.isMainFrame) {
              return url?.scheme == 'https'
                  ? NavigationDecision.navigate
                  : NavigationDecision.prevent;
            }
            if (url != null && PortalPage.permiteNavegacion(url)) {
              return NavigationDecision.navigate;
            }
            _mostrarError('El portal intentó abrir una dirección externa.');
            return NavigationDecision.prevent;
          },
          onPageStarted: (direccion) {
            final url = Uri.tryParse(direccion);
            if (!mounted || url == null || !PortalPage.permiteNavegacion(url)) {
              return;
            }
            setState(() {
              _pagina = url;
              _cargando = true;
              _error = null;
            });
          },
          onPageFinished: (_) => _actualizarHistorial(),
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) {
              _mostrarError('No se pudo cargar el portal. Revisa tu conexión.');
            }
          },
          onHttpError: (error) {
            if (error.request?.uri != _pagina) return;
            final codigo = error.response?.statusCode;
            _mostrarError(
              codigo == null
                  ? 'El portal no respondió.'
                  : 'El portal respondió con un error ($codigo).',
            );
          },
        ),
      );
      if (mounted) await _cargar();
    } catch (_) {
      _mostrarError('No se pudo iniciar la vista del portal.');
    }
  }

  Future<void> _actualizarHistorial() async {
    if (!mounted) return;
    try {
      final puedeVolver = await _web!.canGoBack();
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _puedeVolver = puedeVolver;
      });
    } catch (_) {
      _mostrarError('No se pudo consultar el historial del portal.');
    }
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    setState(() {
      _cargando = false;
      _error = mensaje;
    });
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
      _pagina = widget.url;
    });
    try {
      await _web!.loadRequest(widget.url);
    } catch (_) {
      _mostrarError('No se pudo abrir el portal.');
    }
  }

  Future<void> _volver() async {
    try {
      await _web!.goBack();
    } catch (_) {
      _mostrarError('No se pudo volver a la página anterior.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return PopScope(
      canPop: !_puedeVolver,
      onPopInvokedWithResult: (salio, _) {
        if (!salio && _puedeVolver) _volver();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.titulo),
              Text(
                _pagina.host,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            if (_puedeVolver)
              IconButton(
                tooltip: 'Página anterior',
                onPressed: _volver,
                icon: const Icon(Icons.arrow_back),
              ),
            if (_web != null)
              IconButton(
                tooltip: 'Recargar portal',
                onPressed: _error != null ? _cargar : _web!.reload,
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
        body: SafeArea(
          child: Stack(
            children: [
              if (_web != null) WebViewWidget(controller: _web!),
              if (_web != null && _cargando)
                const LinearProgressIndicator(
                  semanticsLabel: 'Cargando portal',
                ),
              if (_web == null || _error != null)
                Positioned.fill(
                  child: ColoredBox(
                    color: tema.colorScheme.surface,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.language_outlined, size: 28),
                            const SizedBox(height: 12),
                            Text(
                              _error ?? 'Vista web no disponible en este dispositivo.',
                              textAlign: TextAlign.center,
                            ),
                            if (_web != null) ...[
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: _cargar,
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
