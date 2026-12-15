import 'package:geo_connect_espoch/modules/alerts/emergencia.dart';
import 'package:material_ui/material_ui.dart';

class ContactoDialogo extends StatefulWidget {
  const ContactoDialogo({super.key, required this.contactos, this.actual});
  final Contacto? actual;
  final List<Contacto> contactos;
  @override
  State<ContactoDialogo> createState() => _ContactoDialogoState();
}

class _ContactoDialogoState extends State<ContactoDialogo> {
  late final nombre = TextEditingController(text: widget.actual?.nombre);
  late final telefono = TextEditingController(text: widget.actual?.telefono);
  late final correo = TextEditingController(text: widget.actual?.correo);
  String? error;

  void guardar() {
    final n = nombre.text.trim();
    final t = Contacto.limpiar(telefono.text);
    final c = correo.text.trim().toLowerCase();
    final duplicado = widget.contactos
        .where((v) => v != widget.actual)
        .any(
          (v) =>
              (t.isNotEmpty &&
                  Contacto.clave(v.telefono) == Contacto.clave(t)) ||
              (c.isNotEmpty && v.correo == c),
        );
    final aviso = n.isEmpty
        ? 'Escribe el nombre del contacto.'
        : duplicado
        ? 'El teléfono o correo ya está registrado.'
        : Contacto.validar(t, c);
    if (aviso != null) {
      setState(() => error = aviso);
      return;
    }
    Navigator.pop(context, Contacto(n, t, c));
  }

  @override
  void dispose() {
    nombre.dispose();
    telefono.dispose();
    correo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.actual == null ? 'Agregar contacto' : 'Editar contacto'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Ingresa un teléfono móvil, un correo o ambos. Solo los SMS admiten envío automático.',
        ),
        TextField(
          controller: nombre,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Nombre'),
        ),
        TextField(
          controller: telefono,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Teléfono móvil',
            hintText: '09XXXXXXXX',
          ),
        ),
        TextField(
          controller: correo,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Correo del contacto'),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: guardar, child: const Text('Guardar contacto')),
    ],
  );
}
