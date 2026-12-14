import 'dart:convert';

import 'package:geo_connect_espoch/services/etiquetas_salas.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'zonas_fie.dart';

import 'package:geo_connect_espoch/modules/geo/modelos_3d.dart';
import 'package:geo_connect_espoch/widgets/encabezado_poli.dart';
import 'package:geo_connect_espoch/widgets/vista_web_local.dart';
import 'package:material_ui/material_ui.dart';

/// Muestra el modelo 3D de un edificio con el visor de `assets/visor3d/`,
/// con botones de piso para enseñar cómo llegar a cada aula.
class Modelo3dPage extends StatefulWidget {
  const Modelo3dPage({super.key, required this.edificioId, this.zona});

  final String edificioId;
  final String? zona;

  @override
  State<Modelo3dPage> createState() => _Modelo3dPageState();
}

class _Modelo3dPageState extends State<Modelo3dPage> {
  WebViewController? _web;
  late final _remotas = const EtiquetasSalas().cargar();

  Future<void> _iniciar(String mensaje) async {
    if (mensaje != 'planos') return;
    final planos = (await cargarPlanosFie())[widget.edificioId];
    if (!mounted) return;
    await _web?.runJavaScript(
      'window.cargarZonas(${jsonEncode(planos)},${jsonEncode(widget.zona)})',
    );
    final salas = await catalogoFie(await _remotas);
    if (!mounted) return;
    final nombres = {
      for (final s in salas)
        if (s.edificio == widget.edificioId) s.id: s.nombre,
    };
    await _web?.runJavaScript(
      'window.actualizarNombres(${jsonEncode(nombres)})',
    );
  }

  @override
  Widget build(BuildContext context) {
    final modelo = modelosPorEdificio[widget.edificioId];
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
                      alCrear: (web) => _web = web,
                      alRecibirMensaje: _iniciar,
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
