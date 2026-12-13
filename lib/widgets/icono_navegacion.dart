import 'package:material_ui/material_ui.dart';

enum SimboloNavegacion { yankay, calendario, mapa, elearning, cuenta }

class IconoNavegacion extends StatelessWidget {
  const IconoNavegacion({
    super.key,
    required this.simbolo,
    required this.color,
    required this.seleccionado,
  });

  final SimboloNavegacion simbolo;
  final Color color;
  final bool seleccionado;

  static final _pulso = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 36,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 64,
    ),
  ]);

  @override
  Widget build(BuildContext context) {
    final animar = seleccionado && !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(animar),
      tween: Tween(begin: animar ? 0.0 : 1.0, end: 1.0),
      duration: animar ? const Duration(milliseconds: 500) : Duration.zero,
      builder: (context, avance, _) => CustomPaint(
        painter: _TrazosNavegacion(simbolo, color, _pulso.transform(avance)),
        size: Size.square(simbolo == SimboloNavegacion.mapa ? 30 : 28),
      ),
    );
  }
}

class _TrazosNavegacion extends CustomPainter {
  const _TrazosNavegacion(this.simbolo, this.color, this.pulso);

  final SimboloNavegacion simbolo;
  final Color color;
  final double pulso;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final linea = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (simbolo) {
      case SimboloNavegacion.yankay:
        canvas.translate(11.5, 21);
        canvas.rotate(0.09 * pulso);
        canvas.translate(-11.5, -21);
        canvas.drawPath(
          Path()
            ..moveTo(5.5, 21)
            ..lineTo(6.8, 13)
            ..quadraticBezierTo(7.1, 10.8, 8.4, 9.4)
            ..cubicTo(7.2, 7.2, 7.1, 4.2, 7.8, 2.7)
            ..cubicTo(9.3, 3.3, 10.6, 5.7, 10.9, 7.7)
            ..quadraticBezierTo(11.8, 7.4, 12.8, 7.6)
            ..cubicTo(13.1, 5.6, 14.5, 3.1, 16, 2.7)
            ..cubicTo(16.6, 4.4, 16.1, 7.4, 15.2, 9.3)
            ..quadraticBezierTo(16.4, 10.1, 17, 11.4)
            ..lineTo(19.9, 12.5)
            ..quadraticBezierTo(20.6, 12.8, 20.4, 13.8)
            ..quadraticBezierTo(20, 15.9, 17.8, 15.9)
            ..lineTo(14, 15.9)
            ..lineTo(14.5, 21)
            ..close(),
          linea,
        );
        canvas.drawCircle(const Offset(13.3, 11), 0.9, Paint()..color = color);
      case SimboloNavegacion.calendario:
        canvas.drawRRect(
          RRect.fromLTRBR(3.25, 5, 20.75, 21, const Radius.circular(2.2)),
          linea,
        );
        canvas.drawLine(const Offset(3.25, 10), const Offset(20.75, 10), linea);
        canvas.drawLine(const Offset(7.5, 3), const Offset(7.5, 7), linea);
        canvas.drawLine(const Offset(16.5, 3), const Offset(16.5, 7), linea);
        canvas.translate(12, 15.3);
        canvas.rotate(-0.32 * pulso);
        canvas.drawPath(
          Path()
            ..moveTo(-3.2, 0)
            ..lineTo(-0.9, 2.3)
            ..lineTo(3.4, -2.1),
          linea,
        );
      case SimboloNavegacion.mapa:
        canvas.drawPath(
          Path()
            ..moveTo(3, 12.5)
            ..lineTo(8.5, 14.3)
            ..lineTo(16, 12.5)
            ..lineTo(21, 14.3)
            ..lineTo(21, 21)
            ..lineTo(16, 19.2)
            ..lineTo(8.5, 21)
            ..lineTo(3, 19.2)
            ..close()
            ..moveTo(8.5, 14.3)
            ..lineTo(8.5, 21)
            ..moveTo(16, 12.5)
            ..lineTo(16, 19.2),
          linea,
        );
        canvas.translate(0, -1.6 * pulso);
        canvas.drawPath(
          Path()
            ..moveTo(12, 11.8)
            ..cubicTo(10.7, 10.2, 8.2, 8.4, 8.2, 6.1)
            ..cubicTo(8.2, 4, 9.9, 2.4, 12, 2.4)
            ..cubicTo(14.1, 2.4, 15.8, 4, 15.8, 6.1)
            ..cubicTo(15.8, 8.4, 13.3, 10.2, 12, 11.8)
            ..close(),
          linea,
        );
        canvas.drawCircle(const Offset(12, 6.1), 1.05, Paint()..color = color);
      case SimboloNavegacion.elearning:
        canvas.drawRRect(
          RRect.fromLTRBR(2.5, 3.7, 21.5, 17.8, const Radius.circular(2.1)),
          linea,
        );
        canvas.drawLine(const Offset(12, 17.8), const Offset(12, 21), linea);
        canvas.drawLine(const Offset(8, 21), const Offset(16, 21), linea);
        canvas.drawRRect(
          RRect.fromLTRBR(11.8, 6.7, 18, 13, const Radius.circular(0.7)),
          linea,
        );
        canvas.drawLine(
          const Offset(14.3, 9.85),
          const Offset(15.5, 9.85),
          linea,
        );
        canvas.translate(0, -1.15 * pulso);
        canvas.drawCircle(const Offset(7.2, 8.8), 1.35, linea);
        canvas.drawPath(
          Path()
            ..moveTo(5.25, 14.8)
            ..cubicTo(5.25, 11.7, 9.15, 11.7, 9.15, 14.8),
          linea,
        );
      case SimboloNavegacion.cuenta:
        canvas.drawRRect(
          RRect.fromLTRBR(2.7, 5, 21.3, 19, const Radius.circular(2.25)),
          linea,
        );
        canvas.drawLine(const Offset(14, 10), const Offset(18, 10), linea);
        canvas.drawLine(const Offset(14, 14), const Offset(17, 14), linea);
        canvas.translate(0, -1.25 * pulso);
        canvas.drawCircle(const Offset(8.4, 10.1), 1.7, linea);
        canvas.drawPath(
          Path()
            ..moveTo(5.6, 15.9)
            ..cubicTo(5.6, 12.6, 11.2, 12.6, 11.2, 15.9),
          linea,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrazosNavegacion anterior) =>
      anterior.simbolo != simbolo ||
      anterior.color != color ||
      anterior.pulso != pulso;
}
