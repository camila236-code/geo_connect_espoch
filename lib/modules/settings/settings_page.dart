import 'package:geo_connect_espoch/theme/ajustes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Preferencias de accesibilidad persistentes (Hive) que se aplican en vivo.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ajustes = AjustesAccesibilidad.instancia;
    return AnimatedBuilder(
      animation: ajustes,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Configuración'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Volver al menú',
            onPressed: () => context.go('/home'),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Semantics(
              header: true,
              child: Text(
                'Accesibilidad',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Alto contraste'),
              subtitle: const Text('Bordes y textos más marcados'),
              value: ajustes.altoContraste,
              onChanged: ajustes.setAltoContraste,
            ),
            const SizedBox(height: 16),
            Semantics(
              label:
                  'Tamaño de texto ${ajustes.escalaTexto.toStringAsFixed(1)} veces',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tamaño de texto: ${ajustes.escalaTexto.toStringAsFixed(1)}x',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Slider(
                    min: 0.9,
                    max: 1.6,
                    divisions: 7,
                    value: ajustes.escalaTexto,
                    label: '${ajustes.escalaTexto.toStringAsFixed(1)}x',
                    onChanged: ajustes.setEscalaTexto,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Los cambios se guardan en el teléfono y se aplican al instante. '
                  'Los permisos de GPS, micrófono, cámara y notificaciones se '
                  'solicitan al usar cada módulo.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Créditos y licencias',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Pictogramas: ARASAAC (arasaac.org). Autor: Sergio Palao. '
                    'Licencia CC BY-NC-SA 4.0, Gobierno de Aragón. '
                    'Uso académico, sin fines comerciales.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cartografía: © colaboradores de OpenStreetMap (ODbL).',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Geo Connect ESPOCH · versión 1.0.0 · FIE, ESPOCH',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
