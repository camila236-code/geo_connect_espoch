import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class BarraPrincipal extends StatelessWidget {
  const BarraPrincipal({
    super.key,
    required this.rutaActual,
    required this.child,
  });

  final String rutaActual;
  final Widget child;

  static const _rutas = [
    '/yankay',
    '/calendario',
    '/',
    '/elearning',
    '/cuenta',
  ];

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final indice = switch (rutaActual) {
      '/yankay' => 0,
      '/calendario' => 1,
      '/elearning' => 3,
      '/cuenta' => 4,
      _ => 2,
    };

    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colores.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: indice,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (nuevo) {
            if (nuevo != indice) context.go(_rutas[nuevo]);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              label: 'Yankay',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Calendario',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'Mapa',
            ),
            NavigationDestination(
              icon: Icon(Icons.school_outlined),
              label: 'eLearning',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Cuenta',
            ),
          ],
        ),
      ),
    );
  }
}
