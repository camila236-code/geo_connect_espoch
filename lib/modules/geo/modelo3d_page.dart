import 'package:geo_connect_espoch/modules/geo/modelos_3d.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';
import 'package:geo_connect_espoch/widgets/vista_web_local.dart';
import 'package:material_ui/material_ui.dart';

/// Muestra el modelo 3D de un edificio con el visor de `assets/visor3d/`,
/// con botones de piso para enseñar cómo llegar a cada aula.
class Modelo3dPage extends StatelessWidget {
  const Modelo3dPage({super.key, required this.edificioId});

  final String edificioId;

  @override
  Widget build(BuildContext context) {
    final modelo = modelosPorEdificio[edificioId];
    final tema = Theme.of(context);
    return Scaffold(
      appBar: EncabezadoPoli(
        titulo: modelo?.nombre ?? 'Modelo 3D',
        subtitulo: 'Modelo 3D · arrastra para girar',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (modelo != null && !modelo.validado)
            Container(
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
                      'EJEMPLO - VALIDAR: falta confirmar que este modelo '
                      'corresponde a este edificio.',
                      style: TextStyle(
                        color: tema.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: modelo == null
                ? const Center(
                    child: Text('Este edificio aún no tiene modelo 3D.'),
                  )
                // Deja libre la barra de gestos para los botones de piso.
                : SafeArea(
                    top: false,
                    child: VistaWebLocal(
                      ruta:
                          'assets/visor3d/visor.html?modelo='
                          '${Uri.encodeQueryComponent(modelo.archivo)}',
                      descripcion:
                          'Modelo 3D de ${modelo.nombre}. Arrastra para '
                          'girar y pellizca para acercar.',
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
