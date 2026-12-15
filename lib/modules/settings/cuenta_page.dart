import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:geo_connect_espoch/modules/settings/ajustes_alerta.dart';
import 'package:geo_connect_espoch/modules/settings/carnet_page.dart';
import 'package:geo_connect_espoch/modules/settings/perfil_prueba.dart';
import 'package:geo_connect_espoch/modules/settings/settings_page.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

class CuentaPage extends StatelessWidget {
  const CuentaPage({
    super.key,
    required this.preferencias,
    required this.alerta,
    this.seccion,
  });

  final Box<String>? preferencias;
  final AlertaPrueba alerta;
  final SeccionCuenta? seccion;

  @override
  Widget build(BuildContext context) {
    final contenido = switch (seccion) {
      SeccionCuenta.perfil => PerfilPrueba(preferencias: preferencias),
      SeccionCuenta.alerta => AjustesAlerta(
        preferencias: preferencias,
        alerta: alerta,
      ),
      SeccionCuenta.configuracion => SettingsPage(preferencias: preferencias),
      SeccionCuenta.carnet => const CarnetPage(),
      null => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final opcion in SeccionCuenta.values)
            _TarjetaCuenta(seccion: opcion),
        ],
      ),
    };

    return Scaffold(
      appBar: EncabezadoPoli(titulo: seccion?.titulo ?? 'Cuenta'),
      body: SafeArea(
        child: seccion == null
            ? contenido
            : _TransicionTarjetaCuenta(
                seccion: seccion!,
                child: Material(
                  color: Theme.of(context).colorScheme.surface,
                  child: contenido,
                ),
              ),
      ),
    );
  }
}

class _TarjetaCuenta extends StatelessWidget {
  const _TarjetaCuenta({required this.seccion});

  final SeccionCuenta seccion;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _TransicionTarjetaCuenta(
        seccion: seccion,
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 1,
          shadowColor: colores.shadow.withValues(alpha: 0.16),
          color: seccion == SeccionCuenta.perfil
              ? colores.primaryContainer
              : colores.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colores.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: _ContenidoTarjetaCuenta(
            seccion: seccion,
            abrir: () => context.go('/cuenta/${seccion.name}'),
          ),
        ),
      ),
    );
  }
}

class _TransicionTarjetaCuenta extends StatelessWidget {
  const _TransicionTarjetaCuenta({required this.seccion, required this.child});

  final SeccionCuenta seccion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final colores = Theme.of(context).colorScheme;
    final colorTarjeta = seccion == SeccionCuenta.perfil
        ? colores.primaryContainer
        : colores.surface;
    return Hero(
      tag: seccion,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInOutCubic,
      createRectTween: (inicio, fin) => RectTween(begin: inicio, end: fin),
      flightShuttleBuilder: (_, animacion, _, _, _) => ExcludeSemantics(
        child: AnimatedBuilder(
          animation: animacion,
          child: _ContenidoTarjetaCuenta(seccion: seccion),
          builder: (context, contenido) {
            final progreso = animacion.value;
            return Material(
              key: const ValueKey('tarjeta-cuenta-en-transicion'),
              color: Color.lerp(colorTarjeta, colores.surface, progreso),
              elevation: 4 * (1 - progreso),
              borderRadius: BorderRadius.circular(14 * (1 - progreso)),
              clipBehavior: Clip.antiAlias,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Opacity(
                  opacity: (1 - progreso * 2).clamp(0.0, 1.0).toDouble(),
                  child: contenido,
                ),
              ),
            );
          },
        ),
      ),
      child: child,
    );
  }
}

class _ContenidoTarjetaCuenta extends StatelessWidget {
  const _ContenidoTarjetaCuenta({required this.seccion, this.abrir});

  final SeccionCuenta seccion;
  final VoidCallback? abrir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final perfil = seccion == SeccionCuenta.perfil;
    final emergencia = seccion == SeccionCuenta.alerta;
    final acento = emergencia ? colores.tertiary : colores.primary;
    final fondoIcono = emergencia
        ? colores.tertiaryContainer
        : colores.primaryContainer;
    return ListTile(
      minTileHeight: 78,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: perfil ? colores.surface : fondoIcono,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(seccion.icono, color: acento),
      ),
      title: Text(
        seccion.titulo,
        style: tema.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(seccion.descripcion),
      trailing: Icon(Icons.chevron_right_rounded, color: acento),
      onTap: abrir,
    );
  }
}

enum SeccionCuenta {
  perfil(
    'Perfil',
    'Sesión institucional de demostración',
    Icons.badge_outlined,
  ),
  carnet(
    'Carné ESPOCH',
    'Portal ESPOCH Pass y copia sin conexión',
    Icons.credit_card,
  ),
  alerta('Alerta', 'Contactos y aviso de emergencia', Icons.emergency_outlined),
  configuracion(
    'Configuración',
    'Apariencia, mapa de inicio y accesibilidad',
    Icons.tune_rounded,
  );

  const SeccionCuenta(this.titulo, this.descripcion, this.icono);

  final String titulo;
  final String descripcion;
  final IconData icono;
}
