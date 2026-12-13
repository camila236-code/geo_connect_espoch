import 'package:geo_connect_espoch/models/aula.dart';
import 'package:geo_connect_espoch/modules/geo/datos_aulas.dart';
import 'package:geo_connect_espoch/modules/geo/plano_piso.dart';
import 'package:geo_connect_espoch/services/tts_service.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';

/// Recorrido paso a paso desde la entrada del edificio hasta el aula.
class AulaDetallePage extends StatefulWidget {
  const AulaDetallePage({
    super.key,
    required this.edificioId,
    required this.aulaId,
  });

  final String edificioId;
  final String aulaId;

  @override
  State<AulaDetallePage> createState() => _AulaDetallePageState();
}

class _AulaDetallePageState extends State<AulaDetallePage> {
  final TtsService _tts = TtsService();
  int _pasoActual = 0;

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }

  void _irA(int indice, int total) {
    if (indice < 0 || indice >= total) return;
    setState(() => _pasoActual = indice);
    _tts.detener();
  }

  Future<void> _escucharPaso(Aula aula) async {
    final paso = aula.pasos[_pasoActual];
    await _tts.hablar(
      'Paso ${_pasoActual + 1} de ${aula.pasos.length}. ${paso.texto}',
    );
  }

  Future<void> _escucharRuta(Aula aula) async {
    final partes = [
      for (var i = 0; i < aula.pasos.length; i++)
        'Paso ${i + 1}. ${aula.pasos[i].texto}',
    ];
    await _tts.hablar(
      'Ruta al ${aula.codigo}, ${aula.pisoNombre}. ${partes.join(' ')}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final edificio = edificioPorId(widget.edificioId);
    final aula = edificio?.buscarAula(widget.aulaId);

    if (edificio == null || aula == null) {
      return Scaffold(
        appBar: const EncabezadoPoli(titulo: 'Aula'),
        body: const Center(child: Text('No se encontró el aula.')),
      );
    }

    final piso = edificio.pisoDe(aula);
    final total = aula.pasos.length;
    final paso = aula.pasos[_pasoActual];
    final esUltimo = _pasoActual == total - 1;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: EncabezadoPoli(
        titulo: '${aula.codigo} · ${aula.pisoNombre}',
        leading: IconButton(
          tooltip: 'Volver a las aulas',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/bloque/${edificio.id}'),
        ),
        acciones: [
          IconButton(
            tooltip: 'Escuchar toda la ruta',
            icon: const Icon(Icons.volume_up),
            onPressed: () => _escucharRuta(aula),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!edificio.validado)
            Container(
              width: double.infinity,
              color: tema.colorScheme.tertiaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: tema.colorScheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'EJEMPLO - VALIDAR: ruta sin verificar en el edificio.',
                      style: TextStyle(
                        color: tema.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (piso?.planoAsset != null) ...[
                  PlanoPiso(
                    assetPath: piso!.planoAsset!,
                    pasos: aula.pasos,
                    pasoActual: _pasoActual,
                    aspecto: piso.aspectoPlano,
                  ),
                  const SizedBox(height: 16),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Semantics(
                      liveRegion: true,
                      container: true,
                      child: Column(
                        children: [
                          Text(
                            'Paso ${_pasoActual + 1} de $total',
                            style: tema.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (_pasoActual + 1) / total,
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Icon(
                            paso.icono,
                            size: 64,
                            color: tema.colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            paso.texto,
                            textAlign: TextAlign.center,
                            style: tema.textTheme.titleLarge,
                          ),
                          if (esUltimo) ...[
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.flag,
                                  color: tema.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Llegaste al ${aula.codigo}',
                                  style: tema.textTheme.titleSmall,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${aula.nombre} · ${aula.pisoNombre}',
                  style: tema.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Entrada: ${edificio.entrada}',
                  style: tema.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Card(
                  child: ExpansionTile(
                    leading: const Icon(Icons.list_alt),
                    title: const Text('Ver todos los pasos'),
                    children: [
                      for (var i = 0; i < total; i++)
                        ListTile(
                          selected: i == _pasoActual,
                          leading: CircleAvatar(
                            radius: 14,
                            child: Text('${i + 1}'),
                          ),
                          title: Text(aula.pasos[i].texto),
                          trailing: i < _pasoActual
                              ? const Icon(Icons.check, size: 20)
                              : null,
                          onTap: () => _irA(i, total),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _pasoActual == 0 ? null : () => _irA(_pasoActual - 1, total),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Anterior'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Escuchar este paso',
                onPressed: () => _escucharPaso(aula),
                icon: const Icon(Icons.volume_up),
                style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: esUltimo
                      ? null
                      : () => _irA(_pasoActual + 1, total),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Siguiente'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
