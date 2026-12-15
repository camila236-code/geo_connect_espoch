import 'package:flutter/services.dart';
import 'package:geo_connect_espoch/services/enlace_externo.dart';
import 'package:material_ui/material_ui.dart';

class CarnetPage extends StatefulWidget {
  const CarnetPage({super.key});

  @override
  State<CarnetPage> createState() => _CarnetPageState();
}

class _CarnetPageState extends State<CarnetPage> {
  static const _canal = MethodChannel('geo_connect_espoch/carnet');
  static final _portal = Uri.https('carnetdigital.espoch.edu.ec', '/');
  Uint8List? _imagen;
  bool _ocupado = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _operar('leer');
  }

  Future<void> _abrirPortal() async {
    try {
      if (await abrirEnlaceExterno(_portal)) return;
    } on Exception {
      // Se informa desde la pantalla si el navegador no pudo abrirse.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo abrir ESPOCH Pass.')),
    );
  }

  Future<void> _operar(String metodo) async {
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      final imagen = await _canal.invokeMethod<Uint8List>(metodo);
      if (!mounted) return;
      if (metodo != 'importar' || imagen != null) _imagen = imagen;
    } on Exception {
      _error = metodo == 'importar'
          ? 'No se pudo guardar. Elige una imagen PNG o JPG de hasta 10 MB.'
          : 'No se pudo acceder a la copia del carné.';
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _ampliar(Uint8List imagen) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                maxScale: 8,
                child: Image.memory(
                  imagen,
                  fit: BoxFit.contain,
                  semanticLabel: 'Carné ESPOCH ampliado',
                  errorBuilder: (_, _, _) => const Center(
                    child: Text(
                      'No se pudo mostrar el carné.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 8,
                end: 8,
                child: IconButton.filled(
                  tooltip: 'Cerrar vista ampliada',
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmarBorrado() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('¿Borrar la copia guardada?'),
        content: const Text(
          'Puedes volver a importar una imagen cuando quieras.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (mounted && confirmar == true) await _operar('borrar');
  }

  @override
  Widget build(BuildContext context) {
    final imagen = _imagen;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FilledButton.icon(
          onPressed: _abrirPortal,
          icon: const Icon(Icons.open_in_new),
          label: const Text('Abrir ESPOCH Pass'),
        ),
        const SizedBox(height: 24),
        Text(
          'Copia sin conexión',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (imagen == null)
          const Text('Guarda una imagen de tu carné en este dispositivo.')
        else
          GestureDetector(
            onTap: () => _ampliar(imagen),
            child: SizedBox(
              height: 340,
              child: InteractiveViewer(
                child: Image.memory(
                  imagen,
                  fit: BoxFit.contain,
                  semanticLabel: 'Copia guardada del carné ESPOCH',
                  errorBuilder: (_, _, _) => const Center(
                    child: Text(
                      'La imagen no se pudo mostrar. Puedes reemplazarla.',
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (imagen != null)
          FilledButton.tonalIcon(
            onPressed: () => _ampliar(imagen),
            icon: const Icon(Icons.fullscreen),
            label: const Text('Ampliar carné'),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _ocupado ? null : () => _operar('importar'),
          icon: const Icon(Icons.image_outlined),
          label: Text(imagen == null ? 'Importar imagen' : 'Reemplazar imagen'),
        ),
        if (imagen != null)
          TextButton(
            onPressed: _ocupado ? null : _confirmarBorrado,
            child: const Text('Borrar copia'),
          ),
        if (_ocupado) const LinearProgressIndicator(),
        if (_error case final error?) Text(error),
        const SizedBox(height: 12),
        const Text(
          'Si el QR de la copia deja de ser válido, abre ESPOCH Pass.',
        ),
      ],
    );
  }
}
