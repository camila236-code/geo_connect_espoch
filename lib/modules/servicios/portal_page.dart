import 'package:geo_connect_espoch/services/enlace_externo.dart';
import 'package:material_ui/material_ui.dart';

class PortalPage extends StatefulWidget {
  const PortalPage({
    super.key,
    required this.titulo,
    required this.url,
    this.abrir = abrirEnlaceExterno,
  });

  final String titulo;
  final Uri url;
  final Future<bool> Function(Uri) abrir;

  @override
  State<PortalPage> createState() => _PortalPageState();
}

class _PortalPageState extends State<PortalPage> {
  bool _abriendo = false;
  bool _fallo = false;

  Future<void> _abrirPortal() async {
    setState(() {
      _abriendo = true;
      _fallo = false;
    });
    var abierto = false;
    try {
      abierto = await widget.abrir(widget.url);
    } catch (_) {
      // El sistema puede rechazar el enlace sin devolver un resultado.
    }
    if (!mounted) return;
    setState(() {
      _abriendo = false;
      _fallo = !abierto;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(widget.url.host, style: tema.textTheme.titleMedium),
            const SizedBox(height: 6),
            const Text('Se abre en el navegador con tu acceso institucional.'),
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _abriendo ? null : _abrirPortal,
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Abrir portal oficial'),
              ),
            ),
            if (_fallo)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    'No se pudo abrir el portal',
                    style: TextStyle(color: tema.colorScheme.error),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
