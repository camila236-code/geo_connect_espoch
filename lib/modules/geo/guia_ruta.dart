import 'package:geo_connect_espoch/services/etiquetas_salas.dart';
import 'package:material_ui/material_ui.dart';

import 'modelos_3d.dart';

String descripcionSala(EtiquetaSala sala) =>
    "${modelosPorEdificio[sala.edificio]?.nombre} · ${sala.piso == 0 ? 'Planta baja' : 'Piso ${sala.piso}'}";

enum OrigenRuta { gps, mapa }

Future<Object?> elegirSalida(
  BuildContext context,
  EtiquetaSala destino,
  Iterable<EtiquetaSala> salas,
) {
  var filtro = '';
  final opciones = salas
      .where(
        (s) =>
            s.id != destino.id &&
            modelosPorEdificio[s.edificio]?.posicion != null,
      )
      .toList();
  return showModalBottomSheet<Object>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: FractionallySizedBox(
        heightFactor: .78,
        child: StatefulBuilder(
          builder: (ctx, actualizar) {
            final lista = opciones
                .where(
                  (s) => '${s.nombre} ${descripcionSala(s)}'
                      .toLowerCase()
                      .contains(filtro),
                )
                .toList();
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  'Cómo llegar a ${destino.nombre}',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                Text(descripcionSala(destino)),
                const SizedBox(height: 14),
                ListTile(
                  leading: const Icon(Icons.my_location),
                  title: const Text('Desde mi ubicación GPS'),
                  onTap: () => Navigator.pop(ctx, OrigenRuta.gps),
                ),
                ListTile(
                  leading: const Icon(Icons.pin_drop_outlined),
                  title: const Text('Elegir inicio en el mapa'),
                  onTap: () => Navigator.pop(ctx, OrigenRuta.mapa),
                ),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Salir de otra aula o zona',
                  ),
                  onChanged: (texto) =>
                      actualizar(() => filtro = texto.trim().toLowerCase()),
                ),
                if (lista.isEmpty) const Text('Sin coincidencias'),
                for (final sala in lista)
                  ListTile(
                    title: Text(sala.nombre),
                    subtitle: Text(descripcionSala(sala)),
                    onTap: () => Navigator.pop(ctx, sala),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

void mostrarPasos(
  BuildContext context,
  EtiquetaSala destino,
  Map<String, dynamic> ruta,
  EtiquetaSala? salida,
) {
  final mismo = ruta['mismo'] == true;
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Text(destino.nombre, style: Theme.of(ctx).textTheme.titleLarge),
        Text(descripcionSala(destino)),
        const Divider(),
        if (salida != null)
          ListTile(
            leading: const Icon(Icons.trip_origin),
            title: Text('Desde ${salida.nombre}'),
            subtitle: Text(descripcionSala(salida)),
          ),
        if ((ruta['pasos'] as List).isNotEmpty) ...[
          const Text(
            'Sigue las rayas azules por los caminos señalados. Usa los pasos peatonales disponibles.',
          ),
          for (final paso in ruta['pasos'])
            ListTile(
              leading: const Icon(Icons.directions_walk),
              title: Text(paso['accion']),
              subtitle: paso['nombre'] == '' ? null : Text(paso['nombre']),
              trailing: Text('${(paso['metros'] as num).round()} m'),
            ),
        ],
        ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(
            mismo
                ? 'Continúa dentro del edificio'
                : 'Busca la entrada señalizada',
          ),
          subtitle: Text(descripcionSala(destino)),
        ),
        const Text(
          'Las rayas naranjas indican la dirección aproximada. Las puertas, escaleras y pasillos no están verificados. Abre el plano del aula para reconocerla en rojo.',
        ),
      ],
    ),
  );
}
