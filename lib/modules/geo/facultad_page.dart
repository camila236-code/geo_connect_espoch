import 'package:geo_connect_espoch/modules/geo/datos_aulas.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';

/// Bloques/edificios que forman una facultad.
///
/// La FIE tiene varios edificios: aquí se elige en cuál está el aula antes de
/// pedir el recorrido interior.
class FacultadPage extends StatelessWidget {
  const FacultadPage({super.key, required this.lugar});

  final String lugar;

  @override
  Widget build(BuildContext context) {
    final bloques = edificiosDeLugar(lugar);
    final tema = Theme.of(context);

    return Scaffold(
      appBar: EncabezadoPoli(
        titulo: lugar,
        leading: IconButton(
          tooltip: 'Volver al mapa',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/map'),
        ),
      ),
      body: bloques.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Esta facultad todavía no tiene bloques registrados.'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '¿En qué bloque está tu aula?',
                  style: tema.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'La facultad tiene ${bloques.length} bloques con recorrido registrado.',
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                if (lugar == lugarFie)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: tema.colorScheme.secondaryContainer,
                    child: ListTile(
                      leading: Icon(
                        Icons.map_outlined,
                        color: tema.colorScheme.onSecondaryContainer,
                      ),
                      title: Text(
                        'Planos de la FIE',
                        style: TextStyle(
                          color: tema.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Planta baja y segundo piso, con zoom.',
                        style: TextStyle(
                          color: tema.colorScheme.onSecondaryContainer,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: tema.colorScheme.onSecondaryContainer,
                      ),
                      onTap: () => context.push(
                        '/facultad/${Uri.encodeComponent(lugar)}/planos',
                      ),
                    ),
                  ),
                for (final bloque in bloques)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: tema.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.domain,
                              color: tema.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          title: Text(bloque.nombre),
                          subtitle: Text(
                            'Entrada: ${bloque.entrada}\n'
                            '${bloque.aulas.length} aula(s) registrada(s)',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/bloque/${bloque.id}'),
                        ),
                        if (bloque.ingresos.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => context.push(
                                    '/bloque/${bloque.id}/ingreso/'
                                    '${bloque.ingresos.first.id}',
                                  ),
                                  icon: const Icon(Icons.photo_camera_outlined),
                                  label: const Text('Ver ingreso'),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () =>
                                        context.push('/bloque/${bloque.id}'),
                                    icon: const Icon(Icons.signpost),
                                    label: const Text('Aulas'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'EJEMPLO - VALIDAR: los nombres de los bloques y sus entradas '
                  'deben confirmarse en campo.',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
    );
  }
}
