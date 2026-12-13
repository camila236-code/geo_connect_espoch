import 'package:material_ui/material_ui.dart';

/// Transición entre pantallas de la app: desvanecido con desplazamiento
/// lateral, sin animación si el sistema pide reducir movimiento.
class TransicionEspoch extends PageTransitionsBuilder {
  const TransicionEspoch();

  static const _base = FadeForwardsPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _base.transitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return _base.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
