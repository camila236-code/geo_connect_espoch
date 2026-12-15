import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:geo_connect_espoch/modules/alerts/emergencia.dart';
import 'package:geo_connect_espoch/modules/alerts/panel_alerta_prueba.dart';
import 'package:geo_connect_espoch/widgets/icono_navegacion.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

typedef _DestinoBarra = ({String etiqueta, SimboloNavegacion simbolo});

class BarraPrincipal extends StatefulWidget {
  const BarraPrincipal({
    super.key,
    required this.rutaActual,
    required this.alerta,
    required this.child,
  });

  final String rutaActual;
  final AlertaPrueba alerta;
  final Widget child;

  @override
  State<BarraPrincipal> createState() => _BarraPrincipalState();
}

class _BarraPrincipalState extends State<BarraPrincipal>
    with WidgetsBindingObserver {
  static const _rutas = [
    '/yankay',
    '/calendario',
    '/',
    '/elearning',
    '/cuenta',
  ];

  final _zonaCancelar = GlobalKey();
  int? _punteroCuenta;
  bool _abrirAjustes = false;
  bool _sobreCancelar = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _punteroCuenta = null;
      _abrirAjustes = false;
      _sobreCancelar = false;
      if (widget.alerta.fase != FaseAlertaPrueba.completada) {
        widget.alerta.cancelar();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool get _panelVisible =>
      widget.alerta.fase == FaseAlertaPrueba.completada ||
      widget.alerta.fase == FaseAlertaPrueba.armada;

  Future<bool> _cancelarConAtras() async {
    if (!_panelVisible) return false;
    _punteroCuenta = null;
    _abrirAjustes = false;
    widget.alerta.cancelar();
    return true;
  }

  bool _dentro(Offset posicion) {
    if (widget.alerta.fase != FaseAlertaPrueba.armada) return false;
    final zona = _zonaCancelar.currentContext?.findRenderObject() as RenderBox?;
    return zona != null &&
        zona.hasSize &&
        (Offset.zero & zona.size).contains(zona.globalToLocal(posicion));
  }

  Widget _destinoCuenta(Widget destino) => ListenableBuilder(
    listenable: widget.alerta,
    child: destino,
    builder: (context, child) => Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (evento) {
        _sobreCancelar = false;
        _punteroCuenta ??= evento.pointer;
      },
      onPointerMove: (evento) {
        if (evento.pointer != _punteroCuenta) return;
        final dentro = _dentro(evento.position);
        if (dentro != _sobreCancelar) setState(() => _sobreCancelar = dentro);
      },
      onPointerUp: (evento) {
        if (evento.pointer != _punteroCuenta) return;
        _punteroCuenta = null;
        if (_dentro(evento.position)) {
          _sobreCancelar = false;
          widget.alerta.cancelar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Alerta cancelada'),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }
        widget.alerta.soltar();
        if (_abrirAjustes) {
          _abrirAjustes = false;
          context.go('/cuenta?seccion=alerta');
        }
      },
      onPointerCancel: (evento) {
        if (evento.pointer != _punteroCuenta) return;
        _punteroCuenta = null;
        _abrirAjustes = false;
        widget.alerta.cancelar();
      },
      child: RawGestureDetector(
        key: ValueKey(widget.alerta.duracionPulsacion),
        excludeFromSemantics: true,
        gestures: {
          LongPressGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(
                  duration: widget.alerta.duracionPulsacion,
                ),
                (reconocedor) {
                  reconocedor.onLongPressDown = (_) {
                    if (_punteroCuenta != null) widget.alerta.presionar();
                  };
                  reconocedor.onLongPressStart = (_) {
                    if (_punteroCuenta == null) return;
                    widget.alerta.armar();
                    _abrirAjustes = !widget.alerta.activa;
                  };
                  reconocedor.onLongPressCancel = () {
                    if (widget.alerta.fase == FaseAlertaPrueba.manteniendo) {
                      widget.alerta.cancelar();
                    }
                  };
                },
              ),
        },
        child: child,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final indice = switch (widget.rutaActual.split('/')[1]) {
      'yankay' => 0,
      'calendario' => 1,
      'elearning' => 3,
      'cuenta' => 4,
      _ => 2,
    };
    final fondoBarra = colores.primary;
    final duracion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);
    const destinos = <_DestinoBarra>[
      (etiqueta: 'Yankay', simbolo: SimboloNavegacion.yankay),
      (etiqueta: 'Calendario', simbolo: SimboloNavegacion.calendario),
      (etiqueta: 'Mapa', simbolo: SimboloNavegacion.mapa),
      (etiqueta: 'eLearning', simbolo: SimboloNavegacion.elearning),
      (etiqueta: 'Cuenta', simbolo: SimboloNavegacion.cuenta),
    ];

    final contenido = Scaffold(
      body: widget.child,
      bottomNavigationBar: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarContrastEnforced: false,
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(10, 0, 10, 8),
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedContainer(
                  key: const ValueKey('fondo-barra-principal'),
                  duration: duracion,
                  curve: Curves.easeInOutCubic,
                  decoration: BoxDecoration(
                    color: fondoBarra,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: colores.shadow.withValues(alpha: 0.20),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                top: 7,
                child: IgnorePointer(
                  child: AnimatedAlign(
                    key: const ValueKey('indicador-barra-principal'),
                    duration: duracion,
                    curve: Curves.easeOutCubic,
                    alignment: Alignment(
                      2 * indice / (destinos.length - 1) - 1,
                      -1,
                    ),
                    child: FractionallySizedBox(
                      widthFactor: 1 / destinos.length,
                      child: Center(
                        heightFactor: 1,
                        child: Container(
                          width: 20,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colores.onPrimary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < destinos.length; i++)
                    Expanded(
                      child: _botonDeDestino(
                        indice: i,
                        destino: destinos[i],
                        seleccionado: i == indice,
                        duracion: duracion,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final vista = Listener(
      onPointerDown: (evento) {
        if (_punteroCuenta != null && _punteroCuenta != evento.pointer) {
          _punteroCuenta = null;
          _abrirAjustes = false;
          widget.alerta.cancelar();
        }
      },
      child: ListenableBuilder(
        listenable: widget.alerta,
        child: contenido,
        builder: (context, child) {
          final fase = widget.alerta.fase;
          final mostrarPanel = _panelVisible;
          return PopScope(
            canPop: !mostrarPanel,
            onPopInvokedWithResult: (salio, _) {
              if (!salio && mostrarPanel) _cancelarConAtras();
            },
            child: Stack(
              children: [
                ExcludeFocus(
                  excluding: mostrarPanel,
                  child: ExcludeSemantics(
                    excluding: mostrarPanel,
                    child: child!,
                  ),
                ),
                if (fase == FaseAlertaPrueba.manteniendo)
                  PositionedDirectional(
                    start: 12,
                    end: 12,
                    bottom: 88 + MediaQuery.paddingOf(context).bottom,
                    child: IgnorePointer(
                      child: Material(
                        color: colores.inverseSurface,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  widget.alerta.config.real
                                      ? 'Mantén Cuenta para activar la alerta'
                                      : 'Mantén Cuenta pulsado',
                                  style: TextStyle(
                                    color: colores.onInverseSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: 1),
                                duration: widget.alerta.duracionPulsacion,
                                builder: (_, valor, _) =>
                                    LinearProgressIndicator(value: valor),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (mostrarPanel) ...[
                  const Positioned.fill(
                    child: ModalBarrier(
                      dismissible: false,
                      color: Colors.black54,
                    ),
                  ),
                  if (fase == FaseAlertaPrueba.completada)
                    Align(
                      alignment: AlignmentDirectional.bottomCenter,
                      child: PanelAlertaPrueba(alerta: widget.alerta),
                    )
                  else
                    SafeArea(
                      minimum: const EdgeInsets.all(16),
                      child: Stack(
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: ConstrainedBox(
                              key: _zonaCancelar,
                              constraints: const BoxConstraints.tightFor(
                                width: 172,
                              ),
                              child: Material(
                                color: _sobreCancelar
                                    ? colores.primaryContainer
                                    : colores.surface,
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(color: colores.outline),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        _sobreCancelar
                                            ? Icons.cancel
                                            : Icons.backspace_outlined,
                                        color: colores.primary,
                                      ),
                                      const SizedBox(height: 8),
                                      Semantics(
                                        liveRegion: true,
                                        child: Text(
                                          'Suelta aquí para cancelar',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: const Alignment(0, 0.77),
                            child: Material(
                              color: colores.tertiary,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 20,
                                ),
                                child: Text(
                                  _sobreCancelar
                                      ? 'Suelta para cancelar'
                                      : switch (widget.alerta.config.modo) {
                                          ModoAlerta.directo => 'Suelta para enviar SMS de emergencia',
                                          ModoAlerta.manual =>
                                            'Suelta para preparar la alerta',
                                          _ =>
                                            'Suelta para confirmar la prueba',
                                        },
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: colores.onTertiary),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
    if (Router.maybeOf(context)?.backButtonDispatcher == null) return vista;
    return BackButtonListener(
      onBackButtonPressed: _cancelarConAtras,
      child: vista,
    );
  }

  Widget _botonDeDestino({
    required int indice,
    required _DestinoBarra destino,
    required bool seleccionado,
    required Duration duracion,
  }) {
    final frente = Theme.of(context).colorScheme.onPrimary;
    final central = indice == 2;
    final etiqueta = destino.etiqueta;
    final icono = SizedBox.square(
      dimension: central ? 36 : 34,
      child: Center(
        child: IconoNavegacion(
          simbolo: destino.simbolo,
          seleccionado: seleccionado,
          color: frente,
        ),
      ),
    );
    void ir() {
      if (!seleccionado || (indice == 4 && widget.rutaActual != '/cuenta')) {
        context.go(_rutas[indice]);
      }
    }

    final boton = Semantics(
      key: ValueKey('destino-$etiqueta'),
      selected: seleccionado,
      button: true,
      label: etiqueta,
      onTap: ir,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: ir,
          overlayColor: WidgetStatePropertyAll(frente.withValues(alpha: 0.12)),
          excludeFromSemantics: true,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(2, 14, 2, 9),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 44,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: central
                          ? AnimatedContainer(
                              width: 44,
                              height: 44,
                              duration: duracion,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: frente.withValues(
                                  alpha: seleccionado ? 0.16 : 0.08,
                                ),
                              ),
                              child: icono,
                            )
                          : AnimatedOpacity(
                              opacity: seleccionado ? 1 : 0.72,
                              duration: duracion,
                              child: icono,
                            ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    etiqueta,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: frente,
                      fontSize: 11,
                      fontWeight: seleccionado
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return indice == 4 ? _destinoCuenta(boton) : boton;
  }
}
