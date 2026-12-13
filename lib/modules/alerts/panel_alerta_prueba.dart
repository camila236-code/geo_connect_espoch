import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:material_ui/material_ui.dart';

class PanelAlertaPrueba extends StatelessWidget {
  const PanelAlertaPrueba({super.key, required this.alerta});

  final AlertaPrueba alerta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Material(
          color: tema.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  header: true,
                  child: Text(
                    'Prueba completada',
                    style: tema.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Text(alerta.mensaje),
                const SizedBox(height: 8),
                const Text('Esta prueba se queda en este dispositivo.'),
                const SizedBox(height: 16),
                OutlinedButton(
                  autofocus: true,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 48),
                  ),
                  onPressed: alerta.cancelar,
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
