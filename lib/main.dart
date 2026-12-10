import 'package:firebase_core/firebase_core.dart';
import 'package:geo_connect_espoch/modules/alerts/alerts_page.dart';
import 'package:geo_connect_espoch/modules/geo/aula_detalle_page.dart';
import 'package:geo_connect_espoch/modules/geo/campus_25d_page.dart';
import 'package:geo_connect_espoch/modules/geo/edificio_page.dart';
import 'package:geo_connect_espoch/modules/geo/facultad_page.dart';
import 'package:geo_connect_espoch/modules/geo/geo_page.dart';
import 'package:geo_connect_espoch/modules/geo/ingreso_page.dart';
import 'package:geo_connect_espoch/modules/geo/planos_fie_page.dart';
import 'package:geo_connect_espoch/modules/geo/qr_scanner_page.dart';
import 'package:geo_connect_espoch/modules/settings/settings_page.dart';
import 'package:geo_connect_espoch/modules/talkboard/talkboard_page.dart';
import 'package:geo_connect_espoch/modules/voice/voice_page.dart';
import 'package:geo_connect_espoch/theme/ajustes.dart';
import 'package:geo_connect_espoch/theme/app_theme.dart';
import 'package:geo_connect_espoch/widgets/home_menu.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AjustesAccesibilidad.instancia.cargar();
  } catch (_) {
    // Si Hive no está disponible se usan los valores por defecto.
  }
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase aún no está configurado; los demás módulos siguen funcionando.
  }
  runApp(const GeoConnectApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/home', builder: (context, state) => const HomeMenu()),
    GoRoute(path: '/talkboard', builder: (context, state) => const TalkBoardPage()),
    GoRoute(path: '/voice', builder: (context, state) => const VoicePage()),
    GoRoute(path: '/map', builder: (context, state) => const GeoPage()),
    GoRoute(path: '/map25d', builder: (context, state) => const Campus25dPage()),
    GoRoute(path: '/qr', builder: (context, state) => const QrScannerPage()),
    GoRoute(
      path: '/facultad/:lugar',
      builder: (context, state) => FacultadPage(
        lugar: state.pathParameters['lugar']!,
      ),
      routes: [
        GoRoute(
          path: 'planos',
          builder: (context, state) => const PlanosFiePage(),
        ),
      ],
    ),
    GoRoute(
      path: '/bloque/:id',
      builder: (context, state) =>
          EdificioPage(edificioId: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'aula/:aulaId',
          builder: (context, state) => AulaDetallePage(
            edificioId: state.pathParameters['id']!,
            aulaId: state.pathParameters['aulaId']!,
          ),
        ),
        GoRoute(
          path: 'ingreso/:ingresoId',
          builder: (context, state) => IngresoPage(
            edificioId: state.pathParameters['id']!,
            ingresoId: state.pathParameters['ingresoId']!,
          ),
        ),
      ],
    ),
    GoRoute(path: '/help', builder: (context, state) => const AlertsPage()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
  ],
);

class GeoConnectApp extends StatelessWidget {
  const GeoConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ajustes = AjustesAccesibilidad.instancia;
    return AnimatedBuilder(
      animation: ajustes,
      builder: (context, _) => MaterialApp.router(
        title: 'Geo Connect ESPOCH',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(altoContraste: ajustes.altoContraste),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(
                media.textScaler.scale(12) / 12 * ajustes.escalaTexto,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        routerConfig: _router,
      ),
    );
  }
}
