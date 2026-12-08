import 'package:geo_connect_espoch/models/aula.dart';
import 'package:material_ui/material_ui.dart';

/// Plano del piso con la ruta marcada.
///
/// Se activa solo cuando `Piso.planoAsset` tiene un plano validado. Los puntos
/// de cada paso son coordenadas normalizadas (0.0–1.0) sobre la imagen, así
/// funcionan en cualquier tamaño de pantalla.
class PlanoPiso extends StatelessWidget {
  const PlanoPiso({
    super.key,
    required this.assetPath,
    required this.pasos,
    required this.pasoActual,
    this.aspecto = 4 / 3,
  });

  final String assetPath;
  final List<Paso> pasos;
  final int pasoActual;
  final double aspecto;

  @override
  Widget build(BuildContext context) {
    final marcados = <(int, Offset)>[
      for (var i = 0; i < pasos.length; i++)
        if (pasos[i].puntoPlano != null) (i, pasos[i].puntoPlano!),
    ];
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: aspecto,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth;
            final alto = constraints.maxHeight;
            return Semantics(
              label: 'Plano del piso con la ruta marcada',
              image: true,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(assetPath, fit: BoxFit.fill),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RutaInteriorPainter(
                        puntos: [for (final p in marcados) p.$2],
                        pasoActual: pasoActual,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  for (final (indice, punto) in marcados)
                    Positioned(
                      left: punto.dx * ancho - 14,
                      top: punto.dy * alto - 14,
                      child: _Marcador(
                        numero: indice + 1,
                        activo: indice == pasoActual,
                        color: colorScheme.primary,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Marcador extends StatelessWidget {
  const _Marcador({
    required this.numero,
    required this.activo,
    required this.color,
  });

  final int numero;
  final bool activo;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Paso $numero',
      selected: activo,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: activo ? color : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Text(
          '$numero',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: activo ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}

/// Dibuja la línea que une los pasos sobre el plano.
class _RutaInteriorPainter extends CustomPainter {
  const _RutaInteriorPainter({
    required this.puntos,
    required this.pasoActual,
    required this.color,
  });

  final List<Offset> puntos;
  final int pasoActual;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (puntos.length < 2) return;

    final trazo = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final camino = Path()
      ..moveTo(puntos.first.dx * size.width, puntos.first.dy * size.height);
    for (final punto in puntos.skip(1)) {
      camino.lineTo(punto.dx * size.width, punto.dy * size.height);
    }
    canvas.drawPath(camino, trazo);
  }

  @override
  bool shouldRepaint(_RutaInteriorPainter oldDelegate) =>
      oldDelegate.pasoActual != pasoActual || oldDelegate.puntos != puntos;
}
