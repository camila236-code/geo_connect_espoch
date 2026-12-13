import 'package:material_ui/material_ui.dart';

Future<void> mostrarFichaMapa({
  required BuildContext context,
  required String titulo,
  required List<Widget> Function(BuildContext context) contenido,
}) {
  final tema = Theme.of(context);
  final colores = tema.colorScheme;
  final reducirMovimiento = MediaQuery.disableAnimationsOf(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    barrierColor: colores.scrim.withValues(alpha: 0.18),
    sheetAnimationStyle: reducirMovimiento
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: Duration(milliseconds: 300),
            reverseDuration: Duration(milliseconds: 220),
          ),
    builder: (contextoFicha) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.46,
      minChildSize: 0.28,
      maxChildSize: 0.82,
      snap: !reducirMovimiento,
      snapSizes: const [0.46],
      shouldCloseOnMinExtent: false,
      builder: (context, desplazamiento) => SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Material(
          color: colores.surface,
          elevation: 10,
          shadowColor: colores.shadow.withValues(alpha: 0.28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colores.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: ListView(
            controller: desplazamiento,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colores.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(titulo, style: tema.textTheme.titleLarge),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar ficha',
                    onPressed: () => Navigator.of(contextoFicha).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...contenido(contextoFicha),
            ],
          ),
        ),
      ),
    ),
  );
}
