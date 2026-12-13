import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class EncabezadoPoli extends StatelessWidget implements PreferredSizeWidget {
  const EncabezadoPoli({super.key, required this.titulo, this.acciones});

  final String titulo;
  final List<Widget>? acciones;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final estiloTitulo =
        tema.appBarTheme.titleTextStyle ?? tema.textTheme.titleLarge;
    return AppBar(
      backgroundColor: colores.primary,
      foregroundColor: colores.onPrimary,
      titleTextStyle: estiloTitulo?.copyWith(color: colores.onPrimary),
      systemOverlayStyle: SystemUiOverlayStyle.light,
      title: Text(titulo),
      actions: acciones,
    );
  }
}
