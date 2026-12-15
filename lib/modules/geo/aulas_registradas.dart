import 'package:geo_connect_espoch/services/etiquetas_salas.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'zonas_fie.dart';

Future<List<EtiquetaSala>> cargarAulasRegistradas(
  Future<Map<String, EtiquetaSala>> etiquetas,
) async => catalogoFie(await etiquetas);

class AulasRegistradas extends StatelessWidget {
  const AulasRegistradas({
    super.key,
    required this.edificio,
    required this.aulas,
    this.seleccion,
    this.alTrazar,
  });
  final String edificio;
  final String? seleccion;
  final ValueChanged<EtiquetaSala>? alTrazar;
  final Future<List<EtiquetaSala>> aulas;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<EtiquetaSala>>(
    future: aulas,
    builder: (_, snapshot) {
      if (snapshot.hasError) {
        return const Text('No se pudo cargar el catálogo de aulas.');
      }
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final salas = snapshot.data!.where(
        (s) =>
            s.edificio == edificio && (seleccion == null || seleccion == s.id),
      );
      if (salas.isEmpty && seleccion != null) return const SizedBox.shrink();
      if (salas.isEmpty) {
        return const Text('Sin aulas registradas en el catálogo disponible.');
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (seleccion == null)
            Text(
              'Aulas y espacios',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          for (final s in salas)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.nombre),
              subtitle: Text(s.piso == 0 ? 'Planta baja' : 'Piso ${s.piso}'),
              trailing: IconButton(
                icon: const Icon(Icons.directions_walk),
                tooltip: 'Cómo llegar a ${s.nombre}',
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  if (alTrazar != null) {
                    alTrazar!(s);
                  } else {
                    router.push(
                      '/map3d?destino=${Uri.encodeQueryComponent(s.id)}',
                    );
                  }
                },
              ),
              onTap: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.push(
                  '/modelo3d/$edificio?zona=${Uri.encodeQueryComponent(s.id)}',
                );
              },
            ),
        ],
      );
    },
  );
}
