import 'package:geolocator/geolocator.dart';
import 'package:geo_connect_espoch/modules/alerts/alerta_prueba.dart';
import 'package:geo_connect_espoch/modules/alerts/emergencia.dart';

import 'contacto_dialogo.dart';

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
  ConfigEmergencia get _config => widget.alerta.config;

  Future<void> _configurar(ConfigEmergencia config) async {
    final alerta = widget.alerta;
    if (widget.preferencias == null &&
        (config.real || config.contactos.isNotEmpty)) {
      _avisar('No se puede guardar la configuración en este dispositivo.');
      return;
    }
    await _guardar(
      ConfigEmergencia.clave,
      config.guardar(),
      () => alerta.config = config,
    );
  }

  Future<void> _editar([Contacto? actual]) async {
    final nuevo = await showDialog<Contacto>(
      context: context,
      builder: (_) =>
          ContactoDialogo(contactos: _config.contactos, actual: actual),
    );
    if (!mounted || nuevo == null) return;
    final lista = [..._config.contactos];
    if (actual == null) {
      lista.add(nuevo);
    } else {
      lista[lista.indexOf(actual)] = nuevo;
    }
    await _guardarContactos(lista);
  }

  Future<void> _guardarContactos(List<Contacto> lista) {
    var modo = _config.modo;
    if (_config.real && lista.isEmpty) {
      modo = ModoAlerta.apagada;
    } else if (_config.real && !lista.any((c) => c.telefono.isNotEmpty)) {
      modo = ModoAlerta.manual;
    }
    return _configurar(_config.cambiar(contactos: lista, modo: modo));
  }

  Future<bool> _confirmar(String titulo, String aviso, String accion) async =>
      (await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(titulo),
          content: Text(aviso),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Volver'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(accion),
            ),
          ],
        ),
      )) ==
      true;

  Future<void> _quitar(Contacto actual) async {
    if (!await _confirmar(
          '¿Quitar a ${actual.nombre}?',
          'Esta persona dejará de recibir tus alertas.',
          'Quitar',
        ) ||
        !mounted) {
      return;
    }
    await _guardarContactos([..._config.contactos]..remove(actual));
  }

  Future<void> _activar() async {
    if (_config.contactos.isEmpty) {
      _avisar('Agrega primero un contacto.');
      return;
    }
    final sms = _config.contactos.any((c) => c.telefono.isNotEmpty);
    final ok = await _confirmar(
      'Activar alerta de emergencia',
      sms
          ? 'Al mantener pulsado Cuenta y soltar fuera de Cancelar se enviará un SMS a cada número guardado si Android lo permite. Tu operadora puede cobrar por cada parte del mensaje. Los correos requieren envío manual.'
          : 'Solo hay correos guardados. Tendrás que abrir y enviar cada aviso desde tu aplicación de correo.',
      'Activar',
    );
    if (!mounted || !ok) return;
    final directo = sms && await Emergencia.solicitarSms();
    if (!mounted) return;
    await _configurar(
      _config.cambiar(modo: directo ? ModoAlerta.directo : ModoAlerta.manual),
    );
    if (mounted && sms && !directo) {
      _avisar('Sin permiso de SMS. Deberás enviarlos desde Mensajes.');
    }
  }

  Future<void> _enviarAhora() async {
    final config = _config;
    final accion = config.modo == ModoAlerta.directo
        ? 'Enviar SMS'
        : 'Preparar avisos';
    if (await _confirmar(
          'Alerta de emergencia',
          '${widget.alerta.mensaje}\n\nContactos: ${config.contactos.map((c) => c.nombre).join(', ')}\n${config.gps ? "Se incluirá la ubicación si está disponible." : ""}',
          accion,
        ) &&
        mounted &&
        _config == config) {
      widget.alerta.confirmarEmergencia();
    }
  }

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
      // La alerta también funciona sin coordenadas.
    }
    if (!mounted) return;
    setState(() {
      _estadoUbicacion = estado;
      _comprobandoUbicacion = false;
    });
    if (estado == 'Ubicación permitida') {
      await _configurar(_config.cambiar(gps: true));
    }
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
                Text(switch (_config.modo) {
                  ModoAlerta.directo =>
                    'SMS automático activo. El correo se envía manualmente.',
                  ModoAlerta.manual => 'Envío manual. Abre Mensajes o Correo y confirma cada envío.',
                  ModoAlerta.prueba => 'Prueba local. Nadie recibirá mensajes.',
                  ModoAlerta.apagada =>
                    'Agrega contactos y activa la alerta para pedir ayuda.',
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_config.real) ...[
          FilledButton.icon(
            onPressed: _guardando ? null : _enviarAhora,
            icon: const Icon(Icons.emergency_outlined),
            label: const Text('Pedir ayuda ahora'),
          ),
          TextButton(
            onPressed: _guardando
                ? null
                : () => _configurar(_config.cambiar(modo: ModoAlerta.apagada)),
            child: const Text('Desactivar alerta'),
          ),
          if (_config.modo == ModoAlerta.manual &&
              _config.contactos.any((c) => c.telefono.isNotEmpty))
            OutlinedButton(
              onPressed: _guardando ? null : _activar,
              child: const Text('Habilitar SMS automático'),
            ),
          const Text(
            'Mantén pulsado Cuenta. Suelta dentro de Cancelar para anular o fuera para activar la alerta.',
          ),
        ] else ...[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Modo de prueba'),
            subtitle: const Text(
              'Mantén pulsado Cuenta. Suelta dentro de Cancelar para anular o fuera para probar.',
            ),
            value: widget.alerta.activa,
            onChanged: _guardando
                ? null
                : (activo) {
                    _configurar(
                      _config.cambiar(
                        modo: activo ? ModoAlerta.prueba : ModoAlerta.apagada,
                      ),
                    );
                  },
          ),
          if (_config.modo == ModoAlerta.prueba)
            OutlinedButton(
              onPressed: _guardando ? null : _confirmarPrueba,
              child: const Text('Probar alerta'),
            ),
        ],
        const Divider(height: 24),
        Text('Contactos de emergencia', style: tema.textTheme.titleMedium),
        if (_config.contactos.isNotEmpty)
          const Text('Toca un contacto para editarlo.'),
        for (final persona in _config.contactos)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(persona.nombre),
            subtitle: Text(
              [
                persona.telefono,
                persona.correo,
              ].where((s) => s.isNotEmpty).join('\n'),
            ),
            onTap: _guardando ? null : () => _editar(persona),
            trailing: IconButton(
              tooltip: 'Quitar a ${persona.nombre}',
              onPressed: _guardando ? null : () => _quitar(persona),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        OutlinedButton.icon(
          onPressed: _guardando ? null : () => _editar(),
          icon: const Icon(Icons.person_add_alt),
          label: const Text('Agregar contacto'),
        ),
        if (!_config.real && _config.contactos.isNotEmpty)
          FilledButton(
            onPressed: _guardando ? null : _activar,
            child: const Text('Activar alerta real'),
          ),
        const Text(
          'Los contactos se guardan en este dispositivo. Esta función avisa a personas de confianza. No llama a servicios de emergencia.',
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Compartir ubicación'),
          subtitle: Text(
            _config.gps
                ? 'Si el GPS falla, el aviso sale sin ubicación.'
                : _estadoUbicacion,
          ),
          value: _config.gps,
          onChanged: _guardando || _comprobandoUbicacion
              ? null
              : (v) {
                  if (v) {
                    _comprobarUbicacion();
                  } else {
                    _configurar(_config.cambiar(gps: false));
                  }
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
      ],
    );
  }
}
