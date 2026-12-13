import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ControlesMapa extends StatelessWidget {
  const ControlesMapa({
    super.key,
    required this.buscandoUbicacion,
    required this.irAMiUbicacion,
    required this.etiquetaUbicacion,
  });

  final bool buscandoUbicacion;
  final VoidCallback irAMiUbicacion;
  final String etiquetaUbicacion;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              minimumSize: const Size(0, 48),
            ),
            onPressed: () => context.push('/talkboard'),
            icon: const Icon(Icons.grid_view_rounded, size: 18),
            label: const Text('TalkBoard'),
          ),
        ),
        const SizedBox(width: 12),
        Material(
          elevation: 2,
          color: colores.surface,
          shape: CircleBorder(side: BorderSide(color: colores.outlineVariant)),
          child: IconButton(
            tooltip: etiquetaUbicacion,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            color: colores.primary,
            onPressed: buscandoUbicacion ? null : irAMiUbicacion,
            icon: buscandoUbicacion
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }
}

/// Botones para acercar y alejar el mapa, para quien no puede pellizcar.
class BotonesZoom extends StatelessWidget {
  const BotonesZoom({
    super.key,
    required this.alAcercar,
    required this.alAlejar,
  });

  final VoidCallback alAcercar;
  final VoidCallback alAlejar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Material(
      elevation: 2,
      color: colores.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colores.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Acercar',
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            color: colores.primary,
            onPressed: alAcercar,
            icon: const Icon(Icons.add_rounded),
          ),
          IconButton(
            tooltip: 'Alejar',
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            color: colores.primary,
            onPressed: alAlejar,
            icon: const Icon(Icons.remove_rounded),
          ),
        ],
      ),
    );
  }
}
