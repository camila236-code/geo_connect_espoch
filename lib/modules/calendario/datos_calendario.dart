class FechaAcademica {
  FechaAcademica(this.titulo, this.inicio, [DateTime? fin])
    : fin = fin ?? inicio;

  final String titulo;
  final DateTime inicio;
  final DateTime fin;
}

final calendarioOficial = Uri.https(
  'www.espoch.edu.ec',
  '/calendario-academico-2/',
);

// Selección de fechas públicas del período septiembre 2026 – febrero 2027.
final _fechas = [
  FechaAcademica('Inicio del receso académico', DateTime(2026, 12, 25)),
  FechaAcademica('Reinicio de actividades', DateTime(2027, 1, 4)),
  FechaAcademica('Último día de clases', DateTime(2027, 1, 8)),
  FechaAcademica(
    'Actividades de refuerzo académico',
    DateTime(2027, 1, 18),
    DateTime(2027, 1, 22),
  ),
  FechaAcademica(
    'Evaluaciones de recuperación',
    DateTime(2027, 1, 25),
    DateTime(2027, 1, 29),
  ),
  FechaAcademica('Cierre del período académico', DateTime(2027, 2, 5)),
  FechaAcademica(
    'Feriado de Carnaval',
    DateTime(2027, 2, 8),
    DateTime(2027, 2, 9),
  ),
];

List<FechaAcademica> fechasDesde(DateTime hoy) {
  final dia = DateTime(hoy.year, hoy.month, hoy.day);
  return _fechas.where((fecha) => !fecha.fin.isBefore(dia)).toList()
    ..sort((a, b) => a.inicio.compareTo(b.inicio));
}

String cuentaRegresiva(FechaAcademica fecha, DateTime hoy) {
  DateTime diaUtc(DateTime valor) =>
      DateTime.utc(valor.year, valor.month, valor.day);

  final dia = diaUtc(hoy);
  final inicio = diaUtc(fecha.inicio);
  final fin = diaUtc(fecha.fin);
  if (dia.isAfter(fin)) return 'Ya pasó';
  if (inicio != fin && !dia.isBefore(inicio)) return 'En curso';

  final dias = inicio.difference(dia).inDays;
  return switch (dias) {
    0 => 'Es hoy',
    1 => 'Falta 1 día',
    _ => 'Faltan $dias días',
  };
}
