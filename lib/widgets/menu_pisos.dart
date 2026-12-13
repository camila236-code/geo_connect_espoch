import 'package:material_ui/material_ui.dart';

/// Menú desplegable de pisos del mapa 3D. `null` es la vista exterior.
class MenuPisos extends StatefulWidget {
  const MenuPisos({
    super.key,
    required this.pisoActivo,
    required this.alSeleccionar,
  });

  final int? pisoActivo;
  final ValueChanged<int?> alSeleccionar;

  static const pisos = <(int?, String)>[
    (2, 'P2'),
    (1, 'P1'),
    (0, 'PB'),
    (null, 'Ext'),
  ];

  static String etiqueta(int? piso) =>
      pisos.firstWhere((p) => p.$1 == piso, orElse: () => (piso, 'P$piso')).$2;

  @override
  State<MenuPisos> createState() => _MenuPisosState();
}

class _MenuPisosState extends State<MenuPisos> {
  bool _abierto = false;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final duracion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSize(
          duration: duracion,
          alignment: Alignment.bottomCenter,
          child: _abierto
              ? Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: colores.surface,
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (piso, etiqueta) in MenuPisos.pisos)
                          ChoiceChip(
                            label: Text(etiqueta),
                            selected: widget.pisoActivo == piso,
                            selectedColor: colores.primaryContainer,
                            onSelected: (_) {
                              setState(() => _abierto = false);
                              widget.alSeleccionar(piso);
                            },
                          ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        FilledButton.tonalIcon(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => setState(() => _abierto = !_abierto),
          icon: Icon(_abierto ? Icons.close_rounded : Icons.layers_outlined),
          label: Text('Pisos · ${MenuPisos.etiqueta(widget.pisoActivo)}'),
        ),
      ],
    );
  }
}
