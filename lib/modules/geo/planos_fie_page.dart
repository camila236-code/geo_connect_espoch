import 'package:material_ui/material_ui.dart';

/// Plano de referencia de un piso de la FIE.
class PlanoFie {
  const PlanoFie({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.asset,
  });

  final String id;
  final String titulo;
  final String descripcion;

  /// Foto del plano de evacuación publicado en el edificio.
  final String asset;
}

/// Planos de evacuación de la FIE.
///
/// Son fotos de los letreros oficiales del edificio, no planos
/// arquitectónicos: sirven como referencia para ubicarse, pero no se dibuja
/// una ruta sobre ellos porque las posiciones no se han verificado en campo.
const List<PlanoFie> planosFie = [
  PlanoFie(
    id: 'fie-pb',
    titulo: 'Planta baja',
    descripcion:
        'Laboratorios, auditorio, baños y salidas de la planta baja.',
    asset: 'assets/planos/fie_planta_baja.jpg',
  ),
  PlanoFie(
    id: 'fie-p1',
    titulo: 'Primer piso',
    descripcion:
        'Aulas 6–10, ascensor, escaleras y baños (desde fichas fie.dxf).',
    asset: 'assets/planos/fie_primer_piso.png',
  ),
  PlanoFie(
    id: 'fie-p2',
    titulo: 'Segundo piso',
    descripcion: 'Aulas, pasillos y escaleras del segundo piso.',
    asset: 'assets/planos/fie_segundo_piso.jpg',
  ),
];

/// Galería de planos internos de la FIE, con zoom.
class PlanosFiePage extends StatelessWidget {
  const PlanosFiePage({super.key});

  void _abrirPlano(BuildContext context, PlanoFie plano) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 6,
                  child: Center(
                    child: Image.asset(
                      plano.asset,
                      fit: BoxFit.contain,
                      semanticLabel: 'Plano de ${plano.titulo} de la FIE',
                      errorBuilder: (_, _, _) => const _PlanoNoDisponible(),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Pellizca o usa dos dedos para acercar',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Cerrar el plano',
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planos de la FIE'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tema.colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: tema.colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Planos de evacuación del edificio. Son una referencia '
                    'para ubicarse; no reemplazan la señalización del lugar.',
                    style: TextStyle(
                      color: tema.colorScheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final plano in planosFie) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _abrirPlano(context, plano),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: ColoredBox(
                        color: Colors.white,
                        child: Image.asset(
                          plano.asset,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              const _PlanoNoDisponible(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  plano.titulo,
                                  style: tema.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  plano.descripcion,
                                  style: tema.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.zoom_in),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            color: tema.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.pending_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Cobertura completa: Planta baja y Segundo piso (planos '
                      'de evacuación) + Primer piso (plano arquitectónico FIE).',
                      style: tema.textTheme.bodySmall,
                    ),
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

class _PlanoNoDisponible extends StatelessWidget {
  const _PlanoNoDisponible();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Plano no disponible.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
