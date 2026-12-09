import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Resuelve un código QR de ubicación en la FIE a una ruta interna de la app.
String? resolverDestinoQr(String raw) {
  final codigo = raw.trim().toUpperCase();
  switch (codigo) {
    case 'FIE-B1-PB':
      return '/bloque/fie-b1/aula/fie-b1-pb1';
    case 'FIE-B1-P1':
      return '/bloque/fie-b1/aula/fie-b1-p13';
    case 'FIE-B1':
      return '/bloque/fie-b1';
    case 'FIE-B2':
      return '/bloque/fie-b2';
    case 'FIE-B3':
      return '/bloque/fie-b3';
    case 'FIE-25D':
    case 'ESPOCH-25D':
      return '/map25d';
    case 'FIE-PLANOS':
      return '/facultad/${Uri.encodeComponent('Facultad de Informática y Electrónica')}/planos';
    default:
      return null;
  }
}

/// Escáner QR para detectar en qué bloque/piso de la FIE está el usuario.
class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final MobileScannerController _controller = MobileScannerController();
  bool _procesado = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _procesarCodigo(String? valor) {
    if (_procesado || valor == null) return;
    final destino = resolverDestinoQr(valor);
    if (destino == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('QR no reconocido para la FIE: $valor')),
      );
      return;
    }
    setState(() => _procesado = true);
    _controller.stop();
    context.pushReplacement(destino);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear QR del bloque'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/map'),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: tema.colorScheme.primaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              'Apunta la cámara al QR del ingreso o pasillo de la FIE para ubicarte al instante.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: (capture) {
                    if (capture.barcodes.isEmpty) return;
                    _procesarCodigo(capture.barcodes.first.rawValue);
                  },
                ),
                Container(
                  width: 230,
                  height: 230,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.tealAccent, width: 3),
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Demo rápida (si pruebas sin QR impreso):',
                    style: tema.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.qr_code, size: 16),
                        label: const Text('FIE-B1-PB'),
                        onPressed: () => _procesarCodigo('FIE-B1-PB'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.qr_code, size: 16),
                        label: const Text('FIE-B1-P1'),
                        onPressed: () => _procesarCodigo('FIE-B1-P1'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.layers_outlined, size: 16),
                        label: const Text('FIE-25D'),
                        onPressed: () => _procesarCodigo('FIE-25D'),
                      ),
                    ],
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
