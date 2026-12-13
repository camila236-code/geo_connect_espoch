import 'package:geolocator/geolocator.dart';
import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

class AjustesAlerta extends StatefulWidget {
  const AjustesAlerta({
    super.key,
    required this.preferencias,
    required this.alerta,
  });

  final Box<String>? preferencias;
  final AlertaPrueba alerta;

  @override
  State<AjustesAlerta> createState() => _AjustesAlertaState();
}

class _AjustesAlertaState extends State<AjustesAlerta> {
  late final _mensaje = TextEditingController(text: widget.alerta.mensaje);
  bool _guardando = false;
  bool _comprobandoUbicacion = false;
  String _estadoUbicacion = 'Permiso de ubicación sin comprobar';

  Future<void> _guardar(
    String clave,
    String valor,
    VoidCallback aplicar,
  ) async {
    if (_guardando) return;
    setState(() => _guardando = true);
    try {
      await widget.preferencias?.put(clave, valor);
      aplicar();
    } catch (_) {
      if (mounted) _avisar('No se pudo guardar el ajuste.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _avisar(String mensaje) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensaje)));

  Future<void> _comprobarUbicacion() async {
    setState(() => _comprobandoUbicacion = true);
    var estado = 'No se pudo comprobar el permiso de ubicación';
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        estado = 'Ubicación desactivada en Android';
      } else {
        var permiso = await Geolocator.checkPermission();
        if (permiso == LocationPermission.denied) {
          permiso = await Geolocator.requestPermission();
        }
        estado = switch (permiso) {
          LocationPermission.whileInUse ||
          LocationPermission.always => 'Ubicación permitida',
          LocationPermission.deniedForever =>
            'Ubicación denegada en los ajustes de Android',
          _ => 'Ubicación sin permiso',
        };
      }
    } catch (_) {
      // La simulación funciona sin consultar coordenadas.
    }
    if (!mounted) return;
    setState(() {
      _estadoUbicacion = estado;
      _comprobandoUbicacion = false;
    });
  }

  Future<void> _confirmarPrueba() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Iniciar alerta de prueba'),
        content: const Text(
          'La prueba se queda en este dispositivo. Al confirmar, el teléfono vibrará dos veces.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Iniciar prueba'),
          ),
        ],
      ),
    );
    if (mounted && confirmar == true) widget.alerta.completar();
  }

  @override
  void dispose() {
    _mensaje.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colores.tertiaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alerta de emergencia',
                  style: tema.textTheme.titleLarge?.copyWith(
                    color: colores.tertiary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Envío real pendiente de un destinatario autorizado.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Modo de prueba'),
          subtitle: const Text(
            'Mantén pulsado Cuenta hasta que aparezca la zona para cancelar. Suelta para confirmar o desliza hasta esa zona para cancelar.',
          ),
          value: widget.alerta.activa,
          onChanged: _guardando
              ? null
              : (activo) {
                  final alerta = widget.alerta;
                  _guardar(
                    AlertaPrueba.claveActiva,
                    activo.toString(),
                    () => alerta.activa = activo,
                  );
                },
        ),
        const SizedBox(height: 12),
        InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Tiempo de pulsación',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          ),
          child: DropdownButton<int>(
            value: widget.alerta.segundos,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            items: [
              for (final segundos in AlertaPrueba.opcionesDuracion)
                DropdownMenuItem(
                  value: segundos,
                  child: Text('$segundos segundos'),
                ),
            ],
            onChanged: _guardando
                ? null
                : (segundos) {
                    if (segundos == null) return;
                    final alerta = widget.alerta;
                    _guardar(
                      AlertaPrueba.claveDuracion,
                      segundos.toString(),
                      () => alerta.segundos = segundos,
                    );
                  },
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            onPressed: widget.alerta.activa ? _confirmarPrueba : null,
            child: const Text('Probar alerta'),
          ),
        ),
        const Divider(height: 32),
        TextField(
          controller: _mensaje,
          enabled: !_guardando,
          decoration: const InputDecoration(
            labelText: 'Mensaje de alerta',
            border: OutlineInputBorder(),
          ),
          maxLength: 120,
          maxLines: 2,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _guardando
                ? null
                : () {
                    final alerta = widget.alerta;
                    final mensaje = AlertaPrueba.normalizarMensaje(
                      _mensaje.text,
                    );
                    _guardar(AlertaPrueba.claveMensaje, mensaje, () {
                      alerta.mensaje = mensaje;
                      if (mounted) {
                        _mensaje.text = mensaje;
                        _avisar('Mensaje guardado.');
                      }
                    });
                  },
            child: const Text('Guardar mensaje'),
          ),
        ),
        const SizedBox(height: 16),
        Text(_estadoUbicacion),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _comprobandoUbicacion ? null : _comprobarUbicacion,
            child: const Text('Comprobar permiso de ubicación'),
          ),
        ),
      ],
    );
  }
}
