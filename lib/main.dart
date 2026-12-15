import 'package:firebase_core/firebase_core.dart';
import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:geo_connect_espoch/modules/alerts/emergencia.dart';
import 'package:geo_connect_espoch/modules/calendario/calendario_page.dart';
import 'package:geo_connect_espoch/modules/geo/aula_detalle_page.dart';
import 'package:geo_connect_espoch/modules/geo/campus_3d_page.dart';
import 'package:geo_connect_espoch/modules/geo/edificio_page.dart';
import 'package:geo_connect_espoch/modules/geo/facultad_page.dart';
import 'package:geo_connect_espoch/modules/geo/geo_page.dart';
import 'package:geo_connect_espoch/modules/geo/ingreso_page.dart';
import 'package:geo_connect_espoch/modules/geo/mapa_inicio.dart';
import 'package:geo_connect_espoch/modules/geo/modelo3d_page.dart';
import 'package:geo_connect_espoch/modules/geo/planos_fie_page.dart';
import 'package:geo_connect_espoch/modules/servicios/portal_page.dart';
import 'package:geo_connect_espoch/modules/settings/cuenta_page.dart';
import 'package:geo_connect_espoch/modules/settings/settings_page.dart';
import 'package:geo_connect_espoch/modules/talkboard/talkboard_page.dart';
import 'package:geo_connect_espoch/modules/voice/voice_page.dart';
import 'package:geo_connect_espoch/widgets/barra_principal.dart';
import 'package:geo_connect_espoch/widgets/escala_texto.dart';
import 'package:geo_connect_espoch/widgets/transicion_espoch.dart';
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

GoRouter _crearRouter(Box<String>? preferencias, AlertaPrueba alerta) =>
    GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          redirect: (context, state) => MapaInicio.leer(preferencias).ruta,
        ),
        GoRoute(path: '/home', redirect: (context, state) => '/'),
        GoRoute(path: '/map25d', redirect: (context, state) => '/map3d'),
        GoRoute(
          path: '/talkboard',
          builder: (context, state) => const TalkBoardPage(),
        ),
        GoRoute(
          path: '/voice',
          builder: (context, state) =>
              const ScaffoldMessenger(child: VoicePage()),
        ),
        ShellRoute(
          builder: (context, state, child) => BarraPrincipal(
            rutaActual: state.uri.path,
            alerta: alerta,
            child: child,
          ),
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
              path: '/map3d',
              builder: (context, state) =>
                  Campus3dPage(destino: state.uri.queryParameters['destino']),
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
              redirect: (context, state) {
                if (state.uri.path != '/cuenta') return null;
                final seccion = state.uri.queryParameters['seccion'];
                return SeccionCuenta.values.any(
                      (opcion) => opcion.name == seccion,
                    )
                    ? '/cuenta/$seccion'
                    : null;
              },
              builder: (context, state) =>
                  CuentaPage(preferencias: preferencias, alerta: alerta),
              routes: [
                for (final seccion in SeccionCuenta.values)
                  GoRoute(
                    path: seccion.name,
                    pageBuilder: (context, state) {
                      final reducirMovimiento = MediaQuery.disableAnimationsOf(
                        context,
                      );
                      return CustomTransitionPage<void>(
                        key: state.pageKey,
                        transitionDuration: reducirMovimiento
                            ? Duration.zero
                            : const Duration(milliseconds: 320),
                        reverseTransitionDuration: reducirMovimiento
                            ? Duration.zero
                            : const Duration(milliseconds: 260),
                        transitionsBuilder: (context, entrada, _, child) =>
                            FadeTransition(
                              opacity: entrada.drive(
                                CurveTween(curve: Curves.easeOutCubic),
                              ),
                              child: child,
                            ),
                        child: CuentaPage(
                          preferencias: preferencias,
                          alerta: alerta,
                          seccion: seccion,
                        ),
                      );
                    },
                  ),
              ],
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
        GoRoute(
          path: '/modelo3d/:edificioId',
          builder: (context, state) => Modelo3dPage(
            edificioId: state.pathParameters['edificioId']!,
            zona: state.uri.queryParameters['zona'],
          ),
        ),
        GoRoute(
          path: '/help',
          redirect: (context, state) => '/cuenta?seccion=alerta',
        ),
        GoRoute(
          path: '/settings',
          redirect: (context, state) => '/cuenta?seccion=configuracion',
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
  late final _alerta = AlertaPrueba(
    config: ConfigEmergencia.leer(
      widget.preferencias?.get(ConfigEmergencia.clave),
      pruebaAnterior:
          widget.preferencias?.get(AlertaPrueba.claveActiva) == 'true',
    ),
    mensaje:
        widget.preferencias?.get(AlertaPrueba.claveMensaje) ??
        AlertaPrueba.mensajePredeterminado,
    segundos:
        int.tryParse(
          widget.preferencias?.get(AlertaPrueba.claveDuracion) ?? '',
        ) ??
        AlertaPrueba.segundosPredeterminados,
  );
  late final _router = _crearRouter(widget.preferencias, _alerta);

  @override
  void dispose() {
    _router.dispose();
    _alerta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferencias = widget.preferencias;
    if (preferencias == null) return _app(altoContraste: false, tamanoTexto: 1);
    return ValueListenableBuilder<Box<String>>(
      valueListenable: preferencias.listenable(
        keys: [
          SettingsPage.claveAltoContraste,
          SettingsPage.claveTamanoTexto,
          SettingsPage.claveModoOscuro,
        ],
      ),
      builder: (context, caja, _) => _app(
        altoContraste: caja.get(SettingsPage.claveAltoContraste) == 'true',
        modoOscuro: caja.get(SettingsPage.claveModoOscuro) == 'true',
        tamanoTexto:
            double.tryParse(caja.get(SettingsPage.claveTamanoTexto) ?? '') ?? 1,
      ),
    );
  }

  Widget _app({
    required bool altoContraste,
    required double tamanoTexto,
    bool modoOscuro = false,
  }) {
    const rojo = Color(0xFFA62230);
    const rojoOscuro = Color(0xFF7D1726);
    final colores = modoOscuro
        ? ColorScheme.fromSeed(
            seedColor: rojo,
            brightness: Brightness.dark,
            contrastLevel: altoContraste ? 1 : 0,
          )
        : altoContraste
        ? ColorScheme.fromSeed(seedColor: rojo, contrastLevel: 1).copyWith(
            primary: rojoOscuro,
            onPrimary: Colors.white,
            tertiary: rojoOscuro,
            onTertiary: Colors.white,
            surface: Colors.white,
          )
        : ColorScheme.fromSeed(seedColor: rojo).copyWith(
            primary: rojo,
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFF6DFE2),
            onPrimaryContainer: const Color(0xFF55121D),
            tertiary: rojoOscuro,
            onTertiary: Colors.white,
            tertiaryContainer: const Color(0xFFF9E6E7),
            onTertiaryContainer: rojoOscuro,
            surface: Colors.white,
          );
    return MaterialApp.router(
      title: 'Geo Connect ESPOCH',
      debugShowCheckedModeBanner: false,
      // Multiplica la escala del sistema para no perder la preferencia del teléfono.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: EscalaTexto(
            MediaQuery.textScalerOf(context),
            tamanoTexto,
          ),
        ),
        child: child!,
      ),
      theme: ThemeData(
        colorScheme: colores,
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {TargetPlatform.android: TransicionEspoch()},
        ),
        appBarTheme: AppBarThemeData(
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            color: modoOscuro ? colores.onSurface : const Color(0xFF351D22),
            fontSize: 21,
            fontWeight: FontWeight.w600,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}
