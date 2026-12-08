import 'package:geo_connect_espoch/models/aula.dart';
import 'package:geo_connect_espoch/modules/geo/datos_aulas.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Lista de aulas de un edificio con búsqueda por código o nombre.
class EdificioPage extends StatefulWidget {
  const EdificioPage({super.key, required this.edificioId});

  final String edificioId;

  @override
  State<EdificioPage> createState() => _EdificioPageState();
}

class _EdificioPageState extends State<EdificioPage> {
  String _filtro = '';

  @override
  Widget build(BuildContext context) {
    final edificio = edificioPorId(widget.edificioId);
    if (edificio == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edificio')),
        body: const Center(child: Text('No se encontró el edificio.')),
      );
    }

    final consulta = _filtro.trim().toLowerCase();
    final pisos = [
      for (final piso in edificio.pisos)
        (
          piso,
          [
            for (final aula in piso.aulas)
              if (consulta.isEmpty ||
                  aula.codigo.toLowerCase().contains(consulta) ||
                  aula.nombre.toLowerCase().contains(consulta))
                aula,
          ],
        ),
    ];
    final sinResultados = pisos.every((p) => p.$2.isEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          edificio.nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          tooltip: 'Volver a los bloques',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(
                  '/facultad/${Uri.encodeComponent(edificio.lugarCampus)}',
                ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!edificio.validado) const _AvisoValidacion(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar aula',
                hintText: 'Ej. PB-1 o Laboratorio',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (valor) => setState(() => _filtro = valor),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Entrada: ${edificio.entrada}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: sinResultados
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No hay aulas que coincidan con la búsqueda.'),
                    ),
                  )
                : ListView(
                    children: [
                      for (final (piso, aulas) in pisos)
                        if (aulas.isNotEmpty) ...[
                          _EncabezadoPiso(piso: piso),
                          for (final aula in aulas)
                            _TarjetaAula(
                              aula: aula,
                              onTap: () => context.push(
                                '/edificio/${edificio.id}/aula/${aula.id}',
                              ),
                            ),
                        ],
                      const SizedBox(height: 24),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _EncabezadoPiso extends StatelessWidget {
  const _EncabezadoPiso({required this.piso});

  final Piso piso;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          piso.nombre,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
    );
  }
}

class _TarjetaAula extends StatelessWidget {
  const _TarjetaAula({required this.aula, required this.onTap});

  final Aula aula;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.meeting_room,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(aula.codigo),
        subtitle: Text('${aula.nombre} · ${aula.pisoNombre}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _AvisoValidacion extends StatelessWidget {
  const _AvisoValidacion();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        color: colors.tertiaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: colors.onTertiaryContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'EJEMPLO - VALIDAR: los pasos todavía no se verifican en el edificio.',
                style: TextStyle(color: colors.onTertiaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
