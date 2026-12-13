import 'package:geo_connect_espoch/models/aula.dart';
import 'package:geo_connect_espoch/modules/geo/datos_aulas.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';

/// Galería de fotos de un ingreso del edificio.
///
/// Sirve para reconocer la entrada antes de llegar: la persona ve cómo es la
/// puerta y desde dónde empieza el recorrido. Si todavía no hay fotos, se
/// muestra un aviso en lugar de una imagen inventada.
class IngresoPage extends StatefulWidget {
  const IngresoPage({
    super.key,
    required this.edificioId,
    required this.ingresoId,
  });

  final String edificioId;
  final String ingresoId;

  @override
  State<IngresoPage> createState() => _IngresoPageState();
}

class _IngresoPageState extends State<IngresoPage> {
  final PageController _pagina = PageController();
  int _indice = 0;

  @override
  void dispose() {
    _pagina.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edificio = edificioPorId(widget.edificioId);
    Ingreso? ingreso;
    if (edificio != null) {
      for (final item in edificio.ingresos) {
        if (item.id == widget.ingresoId) ingreso = item;
      }
    }

    if (edificio == null || ingreso == null) {
      return Scaffold(
        appBar: const EncabezadoPoli(titulo: 'Ingreso'),
        body: const Center(child: Text('No se encontró el ingreso.')),
      );
    }

    final tema = Theme.of(context);
    final fotos = ingreso.fotos;

    return Scaffold(
      appBar: EncabezadoPoli(
        titulo: '${ingreso.titulo} · ${edificio.nombre}',
        leading: IconButton(
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/bloque/${edificio.id}'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (fotos.isEmpty)
            const _FotoPendiente()
          else ...[
            SizedBox(
              height: 280,
              child: PageView.builder(
                controller: _pagina,
                itemCount: fotos.length,
                onPageChanged: (i) => setState(() => _indice = i),
                itemBuilder: (context, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    fotos[i],
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _FotoPendiente(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (fotos.length > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < fotos.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _indice
                            ? tema.colorScheme.primary
                            : tema.colorScheme.outlineVariant,
                      ),
                    ),
                ],
              ),
          ],
          const SizedBox(height: 16),
          Text(ingreso.titulo, style: tema.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(ingreso.descripcion),
          const SizedBox(height: 12),
          Text(
            'Entrada para la ruta: ${edificio.entrada}',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => context.push('/bloque/${edificio.id}'),
            icon: const Icon(Icons.signpost),
            label: const Text('Ver aulas de este bloque'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          if (!edificio.validado) ...[
            const SizedBox(height: 16),
            Card(
              color: tema.colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'EJEMPLO - VALIDAR: el ingreso y sus fotos deben confirmarse en campo.',
                  style: TextStyle(
                    color: tema.colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FotoPendiente extends StatelessWidget {
  const _FotoPendiente();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Semantics(
      label: 'Foto del ingreso pendiente',
      child: Container(
        height: 240,
        decoration: BoxDecoration(
          color: tema.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tema.colorScheme.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              size: 48,
              color: tema.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              'Foto pendiente',
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Cuando se tome la foto del ingreso se mostrará aquí.',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
