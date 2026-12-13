import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Cabecera curva con degradado rojo-vino que comparten todas las pantallas.
class EncabezadoPoli extends StatelessWidget implements PreferredSizeWidget {
  const EncabezadoPoli({
    super.key,
    required this.titulo,
    this.subtitulo = 'ESPOCH · Telemática',
    this.acciones,
    this.leading,
  });

  final String titulo;
  final String subtitulo;
  final List<Widget>? acciones;
  final Widget? leading;

  /// Alto de la cabecera sin la barra de estado.
  static const alto = kToolbarHeight + 24;

  static const _radio = BorderRadius.vertical(bottom: Radius.circular(24));

  @override
  Size get preferredSize => const Size.fromHeight(alto);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return AppBar(
      toolbarHeight: alto,
      backgroundColor: Colors.transparent,
      foregroundColor: colores.onPrimary,
      iconTheme: IconThemeData(color: colores.onPrimary),
      actionsIconTheme: IconThemeData(color: colores.onPrimary),
      systemOverlayStyle: SystemUiOverlayStyle.light,
      shape: const RoundedRectangleBorder(borderRadius: _radio),
      leading: leading,
      actions: acciones,
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _radio,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colores.primary, colores.tertiary],
          ),
        ),
        // Sin hijo, la caja tomaría alto 0 y el degradado no se vería.
        child: const SizedBox.expand(),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            subtitulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.labelMedium?.copyWith(
              color: colores.onPrimary.withValues(alpha: 0.8),
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.titleLarge?.copyWith(
                color: colores.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
