import 'package:firebase_core/firebase_core.dart';
import 'package:geo_connect_espoch/modules/alerts/alerts_page.dart';
import 'package:geo_connect_espoch/modules/calendario/calendario_page.dart';
import 'package:geo_connect_espoch/modules/geo/aula_detalle_page.dart';
import 'package:geo_connect_espoch/modules/geo/campus_25d_page.dart';
import 'package:geo_connect_espoch/modules/geo/edificio_page.dart';
import 'package:geo_connect_espoch/modules/geo/facultad_page.dart';
import 'package:geo_connect_espoch/modules/geo/geo_page.dart';
import 'package:geo_connect_espoch/modules/geo/ingreso_page.dart';
import 'package:geo_connect_espoch/modules/geo/mapa_inicio.dart';
import 'package:geo_connect_espoch/modules/geo/planos_fie_page.dart';
import 'package:geo_connect_espoch/modules/servicios/portal_page.dart';
import 'package:geo_connect_espoch/modules/settings/settings_page.dart';
import 'package:geo_connect_espoch/modules/talkboard/talkboard_page.dart';
import 'package:geo_connect_espoch/modules/voice/voice_page.dart';
import 'package:geo_connect_espoch/widgets/barra_principal.dart';
import 'package:geo_connect_espoch/widgets/home_menu.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase aún no está configurado; los demás módulos siguen funcionando.
  }
  Box<String>? preferencias;
  try {
    await Hive.initFlutter();
    preferencias = await Hive.openBox<String>('preferencias');
  } catch (_) {
    // El mapa sigue disponible si no se puede leer el almacenamiento local.
  }
  runApp(GeoConnectApp(preferencias: preferencias));
}

GoRouter _crearRouter(Box<String>? preferencias) => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      redirect: (context, state) => MapaInicio.leer(preferencias).ruta,
    ),
    GoRoute(path: '/home', builder: (context, state) => const HomeMenu()),
    GoRoute(
      path: '/talkboard',
      builder: (context, state) => const TalkBoardPage(),
    ),
    GoRoute(path: '/voice', builder: (context, state) => const VoicePage()),
    ShellRoute(
      builder: (context, state, child) =>
          BarraPrincipal(rutaActual: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/yankay',
          builder: (context, state) => PortalPage(
            titulo: 'Yankay',
            url: Uri.https('yankay2.espoch.edu.ec', '/'),
          ),
        ),
        GoRoute(
          path: '/calendario',
          builder: (context, state) => const CalendarioPage(),
        ),
        GoRoute(path: '/map', builder: (context, state) => const GeoPage()),
        GoRoute(
          path: '/map25d',
          builder: (context, state) => const Campus25dPage(),
        ),
        GoRoute(
          path: '/elearning',
          builder: (context, state) => PortalPage(
            titulo: 'eLearning',
            url: Uri.https('elearning.espoch.edu.ec', '/'),
          ),
        ),
        GoRoute(
          path: '/cuenta',
          builder: (context, state) =>
              SettingsPage(preferencias: preferencias, enCuenta: true),
        ),
      ],
    ),
    GoRoute(
      path: '/facultad/:lugar',
      builder: (context, state) =>
          FacultadPage(lugar: state.pathParameters['lugar']!),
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
    GoRoute(
      path: '/settings',
      builder: (context, state) => SettingsPage(preferencias: preferencias),
    ),
  ],
);

class GeoConnectApp extends StatefulWidget {
  const GeoConnectApp({super.key, this.preferencias});

  final Box<String>? preferencias;

  @override
  State<GeoConnectApp> createState() => _GeoConnectAppState();
}

class _GeoConnectAppState extends State<GeoConnectApp> {
  late final _router = _crearRouter(widget.preferencias);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const verde = Color(0xFF075A35);
    const rojo = Color(0xFFA62230);
    final colores = ColorScheme.fromSeed(seedColor: verde).copyWith(
      primary: verde,
      onPrimary: Colors.white,
      tertiary: rojo,
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFF9E6E7),
      onTertiaryContainer: rojo,
      surface: Colors.white,
    );
    return MaterialApp.router(
      title: 'Geo Connect ESPOCH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colores,
        useMaterial3: true,
        appBarTheme: const AppBarThemeData(scrolledUnderElevation: 0),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: colores.surface,
          elevation: 0,
          indicatorColor: colores.tertiaryContainer,
          iconTheme: WidgetStateProperty.resolveWith(
            (estados) => IconThemeData(
              color: estados.contains(WidgetState.selected)
                  ? colores.onTertiaryContainer
                  : colores.onSurfaceVariant,
            ),
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}
