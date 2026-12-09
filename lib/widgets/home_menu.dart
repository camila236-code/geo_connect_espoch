import 'package:geo_connect_espoch/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _Opcion {
  const _Opcion({
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.color,
    required this.ruta,
  });

  final String titulo;
  final String subtitulo;
  final IconData icono;
  final Color color;
  final String ruta;
}

/// Menú principal con cinco módulos y dos accesos rápidos.
///
/// Cada tarjeta mide más de 48 dp de alto y expone una etiqueta completa a los
/// lectores de pantalla (TalkBack).
class HomeMenu extends StatelessWidget {
  const HomeMenu({super.key});

  static const _opciones = <_Opcion>[
    _Opcion(
      titulo: 'TalkBoard Connect',
      subtitulo: 'Comunícate con pictogramas y voz',
      icono: Icons.grid_view_rounded,
      color: AppColors.talkboard,
      ruta: '/talkboard',
    ),
    _Opcion(
      titulo: 'Voz a texto',
      subtitulo: 'Dicta y convierte tu voz en texto',
      icono: Icons.mic_none_rounded,
      color: AppColors.voice,
      ruta: '/voice',
    ),
    _Opcion(
      titulo: 'GeoESPOCH',
      subtitulo: 'Encuentra edificios y aulas del campus',
      icono: Icons.map_outlined,
      color: AppColors.geo,
      ruta: '/map',
    ),
    _Opcion(
      titulo: 'Alertas',
      subtitulo: 'Pide ayuda con tu ubicación',
      icono: Icons.help_outline_rounded,
      color: AppColors.alerts,
      ruta: '/help',
    ),
    _Opcion(
      titulo: 'Configuración',
      subtitulo: 'Ajusta texto, contraste y permisos',
      icono: Icons.settings_outlined,
      color: AppColors.settings,
      ruta: '/settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            const _Encabezado(),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(
                '¿Qué necesitas hoy?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Cinco módulos, una sola app. Elige el que necesites.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            for (final opcion in _opciones)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TarjetaModulo(opcion: opcion),
              ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Accesos rápidos',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _AccesoRapido(
                    icono: Icons.qr_code_scanner_rounded,
                    etiqueta: 'Escanear QR',
                    ruta: '/qr',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AccesoRapido(
                    icono: Icons.view_in_ar_rounded,
                    etiqueta: 'Mapa 2.5D',
                    ruta: '/map25d',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Proyecto de la FIE · ESPOCH',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cabecera con la marca y el contexto institucional.
class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.tealDark, AppColors.teal],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                'assets/branding/logo.png',
                semanticLabel: 'Logotipo de Geo Connect ESPOCH',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Geo Connect ESPOCH',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Comunicación, orientación y asistencia inclusiva',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta grande de módulo: icono en círculo de color + texto + flecha.
class _TarjetaModulo extends StatelessWidget {
  const _TarjetaModulo({required this.opcion});

  final _Opcion opcion;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${opcion.titulo}. ${opcion.subtitulo}',
      child: ExcludeSemantics(
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.card),
            onTap: () => context.go(opcion.ruta),
            child: Container(
              constraints: const BoxConstraints(minHeight: 78),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: opcion.color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(opcion.icono, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          opcion.titulo,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          opcion.subtitulo,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón secundario de media fila para funciones nuevas.
class _AccesoRapido extends StatelessWidget {
  const _AccesoRapido({
    required this.icono,
    required this.etiqueta,
    required this.ruta,
  });

  final IconData icono;
  final String etiqueta;
  final String ruta;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: etiqueta,
      child: ExcludeSemantics(
        child: OutlinedButton.icon(
          onPressed: () => context.go(ruta),
          icon: Icon(icono, size: 22),
          label: Text(etiqueta, maxLines: 1, overflow: TextOverflow.ellipsis),
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.teal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(48, 56),
          ),
        ),
      ),
    );
  }
}
