import 'package:geo_connect_espoch/modules/geo/mapa_inicio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.preferencias});

  final Box<String>? preferencias;

  static const claveAltoContraste = 'altoContraste';
  static const claveTamanoTexto = 'tamanoTexto';
  static const claveModoOscuro = 'modoOscuro';

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _guardandoMapa = false;
  late bool _altoContraste =
      widget.preferencias?.get(SettingsPage.claveAltoContraste) == 'true';
  late double _tamanoTexto =
      (double.tryParse(
                widget.preferencias?.get(SettingsPage.claveTamanoTexto) ?? '',
              ) ??
              1.0)
          .clamp(0.8, 1.6);

  Future<void> _guardar(String clave, String valor) async {
    try {
      await widget.preferencias?.put(clave, valor);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la preferencia.')),
      );
    }
  }

  Future<void> _guardarMapa(MapaInicio? mapa) async {
    final preferencias = widget.preferencias;
    if (mapa == null || preferencias == null || _guardandoMapa) return;

    setState(() => _guardandoMapa = true);
    try {
      await preferencias.put(MapaInicio.clave, mapa.name);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el mapa de inicio.')),
      );
    } finally {
      if (mounted) setState(() => _guardandoMapa = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Semantics(
          header: true,
          child: Text(
            'Mapa al abrir la app',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        RadioGroup<MapaInicio>(
          groupValue: MapaInicio.leer(widget.preferencias),
          onChanged: _guardarMapa,
          child: Column(
            children: [
              RadioListTile<MapaInicio>(
                value: MapaInicio.dosD,
                title: const Text('Mapa 2D'),
                enabled: widget.preferencias != null && !_guardandoMapa,
              ),
              RadioListTile<MapaInicio>(
                value: MapaInicio.tresD,
                title: const Text('Mapa 3D'),
                enabled: widget.preferencias != null && !_guardandoMapa,
              ),
            ],
          ),
        ),
        if (widget.preferencias == null)
          const Text('No se pudo abrir el almacenamiento de preferencias.'),
        const Divider(height: 32),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Modo oscuro'),
          trailing: Switch(
            value:
                widget.preferencias?.get(SettingsPage.claveModoOscuro) ==
                'true',
            onChanged: widget.preferencias == null
                ? null
                : (valor) => _guardar(SettingsPage.claveModoOscuro, '$valor'),
          ),
        ),
        const Divider(height: 32),
        Semantics(
          header: true,
          child: Text(
            'Accesibilidad',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('Alto contraste'),
          subtitle: const Text('Aumenta el contraste de la interfaz'),
          value: _altoContraste,
          onChanged: (valor) {
            setState(() => _altoContraste = valor);
            _guardar(SettingsPage.claveAltoContraste, '$valor');
          },
        ),
        const SizedBox(height: 16),
        Semantics(
          label: 'Tamaño de texto ${_tamanoTexto.toStringAsFixed(1)} veces',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tamaño de texto: ${_tamanoTexto.toStringAsFixed(1)}x',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                min: 0.8,
                max: 1.6,
                divisions: 8,
                value: _tamanoTexto,
                onChanged: (valor) {
                  setState(() => _tamanoTexto = valor);
                  _guardar(SettingsPage.claveTamanoTexto, '$valor');
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Los permisos de GPS, micrófono y notificaciones se solicitan al usar cada módulo.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AboutListTile(
          icon: const Icon(Icons.info_outline),
          applicationName: 'Geo Connect',
          // shortcut: copia manual de la versión de pubspec.yaml; pasar a package_info_plus si cambia seguido.
          applicationVersion: '1.0.0',
          applicationIcon: Image.asset(
            'assets/branding/icono.png',
            width: 48,
            height: 48,
          ),
          applicationLegalese:
              'Proyecto académico de Redes Inalámbricas y Móviles '
              '(Telemática); no es una aplicación oficial de la ESPOCH.',
          child: const Text('Acerca de Geo Connect'),
        ),
      ],
    );
  }
}
