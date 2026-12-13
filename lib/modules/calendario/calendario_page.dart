import 'package:geo_connect_espoch/modules/calendario/datos_calendario.dart';
import 'package:geo_connect_espoch/services/enlace_externo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';

class CalendarioPage extends StatelessWidget {
  const CalendarioPage({super.key, this.hoy, this.abrir = abrirEnlaceExterno});

  final DateTime? hoy;
  final Future<bool> Function(Uri) abrir;

  static const _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  String _fechaCorta(DateTime fecha) =>
      '${fecha.day} de ${_meses[fecha.month - 1]}';

  String _rango(FechaAcademica fecha) {
    final inicio = fecha.inicio;
    final fin = fecha.fin;
    if (inicio == fin) return _fechaCorta(inicio);
    if (inicio.month == fin.month && inicio.year == fin.year) {
      return '${inicio.day}–${_fechaCorta(fin)}';
    }
    return '${_fechaCorta(inicio)} – ${_fechaCorta(fin)}';
  }

  Widget _tarjetaProxima(ThemeData tema, FechaAcademica fecha, DateTime dia) {
    return Card(
      color: tema.colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      semanticContainer: false,
      child: Semantics(
        container: true,
        child: Padding(
          padding: const EdgeInsets.all(16),
          // Color de texto ligado al fondo para que se lea también en alto contraste.
          child: DefaultTextStyle.merge(
            style: TextStyle(color: tema.colorScheme.onPrimaryContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Próximo',
                  style: tema.textTheme.labelMedium?.copyWith(
                    color: tema.colorScheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  fecha.titulo,
                  style: tema.textTheme.titleMedium?.copyWith(
                    color: tema.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(_rango(fecha)),
                Text(
                  cuentaRegresiva(fecha, dia),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _verFuente(BuildContext context) async {
    try {
      if (await abrir(calendarioOficial)) return;
    } catch (_) {
      // El calendario incluido sigue disponible sin el navegador.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo abrir el calendario oficial.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final dia = hoy ?? DateTime.now();
    final proximas = fechasDesde(dia);
    final porMes = <(int, int), List<FechaAcademica>>{};
    for (final fecha in proximas) {
      final mes = (fecha.inicio.year, fecha.inicio.month);
      porMes.putIfAbsent(mes, () => []).add(fecha);
    }

    return Scaffold(
      appBar: const EncabezadoPoli(titulo: 'Calendario académico'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          children: [
            Text(
              'Septiembre 2026 – febrero 2027',
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (proximas.isEmpty)
              const Text('No hay próximas fechas en esta copia')
            else
              _tarjetaProxima(tema, proximas.first, dia),
            for (final MapEntry(key: (anio, mes), value: fechas)
                in porMes.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 4),
                child: Semantics(
                  header: true,
                  child: Text(
                    '${_meses[mes - 1]} de $anio',
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: tema.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              for (final fecha in fechas) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(fecha.titulo),
                  subtitle: Text(_rango(fecha)),
                ),
                const Divider(height: 1),
              ],
            ],
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => _verFuente(context),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Ver calendario oficial'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
