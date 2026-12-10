import 'package:material_ui/material_ui.dart';

/// Identidad visual de Geo Connect ESPOCH.
///
/// Un solo color institucional (teal) con acentos por módulo. Los contrastes
/// se eligieron para cumplir WCAG AA sobre fondo claro.
abstract final class AppColors {
  static const teal = Color(0xFF00695C);
  static const tealDark = Color(0xFF004D40);
  static const accent = Color(0xFF26C6DA);

  static const background = Color(0xFFF6F8F7);
  static const surface = Colors.white;
  static const outline = Color(0xFFD8E0DE);
  static const textPrimary = Color(0xFF1B2422);
  static const textSecondary = Color(0xFF54635F);

  // Acentos por módulo (todos con texto blanco encima).
  static const talkboard = Color(0xFF00796B);
  static const voice = Color(0xFF1565C0);
  static const geo = Color(0xFF5E35B1);
  static const alerts = Color(0xFFC62828);
  static const settings = Color(0xFF455A64);
}

abstract final class AppRadii {
  static const card = 20.0;
  static const button = 16.0;
}

ThemeData buildAppTheme({bool altoContraste = false}) {
  final fondo = altoContraste ? Colors.white : AppColors.background;
  final borde = altoContraste ? const Color(0xFF54635F) : AppColors.outline;
  final textoPrincipal = altoContraste ? Colors.black : AppColors.textPrimary;
  final textoSecundario = altoContraste ? const Color(0xFF1B2422) : AppColors.textSecondary;

  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.teal,
    primary: AppColors.teal,
    secondary: AppColors.accent,
    surface: AppColors.surface,
  );

  final base = ThemeData(colorScheme: scheme, useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: fondo,
    textTheme: base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: textoPrincipal,
        letterSpacing: -0.5,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: textoPrincipal,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: textoPrincipal,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: textoPrincipal,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        color: textoSecundario,
        height: 1.35,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: fondo,
      surfaceTintColor: Colors.transparent,
      foregroundColor: textoPrincipal,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: textoPrincipal,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: borde, width: altoContraste ? 1.6 : 1),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: borde,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(48, 52),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        side: BorderSide(color: borde),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.button),
        borderSide: BorderSide(color: borde),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.button),
        borderSide: BorderSide(color: borde),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
  );
}
