import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:geo_connect_espoch/services/enlace_externo.dart';
import 'package:material_ui/material_ui.dart';

class PanelAlertaPrueba extends StatelessWidget {
  const PanelAlertaPrueba({super.key, required this.alerta});

  final AlertaPrueba alerta;

  Future<void> _abrir(BuildContext context, Uri uri) async {
    try {
      if (await abrirEnlaceExterno(uri)) return;
    } catch (_) {
      // El texto permanece disponible para copiarlo.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir la aplicación. Copia el aviso para enviarlo.',
          ),
        ),
      );
    }
  }

  List<Widget> _avisos(BuildContext context) {
    final texto = alerta.textoAviso;
    if (texto == null) {
      return [
        const LinearProgressIndicator(),
        const Text('Buscando ubicación…'),
      ];
    }
    final cuerpo = Uri.encodeComponent(texto);
    return [
      SelectableText(texto),
      if (alerta.sinGps)
        const Text('Ubicación no disponible. El aviso no incluye coordenadas.'),
      for (final c in alerta.config.contactos) ...[
        const Divider(height: 24),
        Text(c.nombre, style: Theme.of(context).textTheme.titleMedium),
        if (c.telefono.isNotEmpty) ...[
          SelectableText(c.telefono),
          Semantics(
            liveRegion: true,
            child: Text(switch (alerta.estados[c.telefono]) {
              'enviado' =>
                'Android confirmó el envío del SMS. Entrega sin verificar.',
              'enviando' => 'Enviando SMS…',
              'fallo' => 'Falló el envío de una o más partes del SMS.',
              'manual' => 'SMS pendiente de envío manual.',
              _ => 'Sin confirmación de envío. Verifica antes de repetir.',
            }),
          ),
          if (!{'enviado', 'enviando'}.contains(alerta.estados[c.telefono]))
            OutlinedButton.icon(
              onPressed: () =>
                  _abrir(context, Uri.parse('sms:${c.telefono}?body=$cuerpo')),
              icon: const Icon(Icons.sms_outlined),
              label: const Text('Abrir Mensajes'),
            ),
        ],
        if (c.correo.isNotEmpty) ...[
          SelectableText(c.correo),
          OutlinedButton.icon(
            onPressed: () => _abrir(
              context,
              Uri(
                scheme: 'mailto',
                path: c.correo,
                query: 'subject=Emergencia%20Geo%20Connect&body=$cuerpo',
              ),
            ),
            icon: const Icon(Icons.mail_outline),
            label: const Text('Preparar correo'),
          ),
        ],
      ],
      if (alerta.config.contactos.any((c) => c.correo.isNotEmpty) ||
          alerta.estados.values.any((s) => s != 'enviado' && s != 'enviando'))
        const Text(
          'En Mensajes o Correo debes pulsar Enviar para cada contacto.',
        ),
    ];
  }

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
                    alerta.config.real
                        ? 'Alerta de emergencia'
                        : 'Prueba completada',
                    style: tema.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                if (alerta.config.real)
                  ..._avisos(context)
                else ...[
                  Text(alerta.mensaje),
                  const SizedBox(height: 8),
                  const Text('Esta prueba se queda en este dispositivo.'),
                ],
                const SizedBox(height: 16),
                OutlinedButton(
                  autofocus: true,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 48),
                  ),
                  onPressed: alerta.enviando ? null : alerta.cancelar,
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
