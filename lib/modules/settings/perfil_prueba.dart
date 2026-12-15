import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

class PerfilPrueba extends StatefulWidget {
  const PerfilPrueba({super.key, required this.preferencias});

  final Box<String>? preferencias;

  @override
  State<PerfilPrueba> createState() => _PerfilPruebaState();
}

class _PerfilPruebaState extends State<PerfilPrueba> {
  static const _claveCorreo = 'correo_institucional_prueba';
  static const _ejemplo = 'estudiante.demo@espoch.edu.ec';
  static final _formato = RegExp(
    r'^[a-z0-9]+(?:[._-][a-z0-9]+)*@espoch\.edu\.ec$',
  );
  final _formulario = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  late String? _sesion = widget.preferencias?.get(_claveCorreo);
  bool _guardando = false;
  String? _error;

  String? _validar(String? correo) =>
      _formato.hasMatch(correo?.trim().toLowerCase() ?? '')
      ? null
      : 'Usa un correo con el dominio @espoch.edu.ec.';

  Future<void> _cambiarSesion(String? correo) async {
    if (_guardando) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      if (correo == null) {
        await widget.preferencias?.delete(_claveCorreo);
      } else {
        await widget.preferencias?.put(_claveCorreo, correo);
      }
      if (!mounted) return;
      _contrasena.clear();
      if (correo == null) _correo.clear();
      setState(() => _sesion = correo);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo guardar la sesión de prueba.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _entrar() {
    if (_formulario.currentState!.validate()) {
      _cambiarSesion(_correo.text.trim().toLowerCase());
    }
  }

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final sesion = _sesion;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colores.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.badge_outlined, color: colores.onPrimary, size: 26),
                const SizedBox(height: 12),
                Text(
                  sesion == null
                      ? 'Correo institucional'
                      : 'Sesión del prototipo',
                  style: tema.textTheme.titleLarge?.copyWith(
                    color: colores.onPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  sesion ?? 'Usa tu correo @espoch.edu.ec y una contraseña ficticia. Esta demostración solo comprueba el dominio.',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: colores.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (sesion == null)
          Form(
            key: _formulario,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _correo,
                  enabled: !_guardando,
                  validator: _validar,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Correo institucional',
                    hintText: _ejemplo,
                    prefixIcon: Icon(Icons.mail_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contrasena,
                  enabled: !_guardando,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: null,
                  validator: (valor) => valor == null || valor.isEmpty
                      ? 'Escribe una contraseña ficticia.'
                      : null,
                  onFieldSubmitted: (_) => _entrar(),
                  decoration: const InputDecoration(
                    labelText: 'Contraseña ficticia',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _guardando ? null : _entrar,
                  child: const Text('Iniciar sesión'),
                ),
              ],
            ),
          )
        else
          OutlinedButton.icon(
            onPressed: _guardando ? null : () => _cambiarSesion(null),
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
        const SizedBox(height: 12),
        Text(
          widget.preferencias == null
              ? 'Almacenamiento no disponible. La sesión es temporal.'
              : 'Solo se guarda el correo en este dispositivo. La contraseña no se guarda ni se envía.',
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(error, style: TextStyle(color: colores.error)),
          ),
        ],
      ],
    );
  }
}
