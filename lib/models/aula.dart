import 'package:material_ui/material_ui.dart';

/// Un paso de una ruta interior: qué hacer y qué icono lo representa.
class Paso {
  const Paso({required this.texto, required this.icono, this.puntoPlano});

  final String texto;
  final IconData icono;

  /// Coordenada normalizada (0.0–1.0) sobre la imagen del plano del piso.
  /// Es `null` mientras no exista un plano validado.
  final Offset? puntoPlano;
}

/// Aula concreta de un edificio, con los pasos para llegar desde la entrada.
class Aula {
  const Aula({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.pisoNumero,
    required this.pisoNombre,
    required this.pasos,
  });

  /// Identificador estable para rutas y búsquedas.
  final String id;

  /// Código que aparece en la puerta del aula (ej. "PB-1").
  final String codigo;
  final String nombre;
  final int pisoNumero;
  final String pisoNombre;
  final List<Paso> pasos;
}

/// Piso del edificio. Puede tener o no un plano validado.
class Piso {
  const Piso({
    required this.numero,
    required this.nombre,
    required this.aulas,
    this.planoAsset,
    this.aspectoPlano = 4 / 3,
  });

  final int numero;
  final String nombre;
  final List<Aula> aulas;

  /// Ruta del asset del plano (ej. `assets/planos/fie_pb.png`).
  /// `null` mientras no se tenga un plano validado: la app sigue funcionando
  /// solo con los pasos.
  final String? planoAsset;

  /// Relación ancho/alto de la imagen del plano, para ubicar los puntos.
  final double aspectoPlano;
}

/// Ingreso (puerta o acceso) de un edificio, con fotos de referencia.
///
/// Las fotos son opcionales: mientras `fotos` esté vacío la app muestra un
/// marcador de "foto pendiente" en lugar de inventar una imagen.
class Ingreso {
  const Ingreso({
    required this.id,
    required this.titulo,
    required this.descripcion,
    this.fotos = const [],
  });

  final String id;
  final String titulo;
  final String descripcion;

  /// Rutas de assets, por ejemplo `assets/ingresos/fie_b1_principal_1.jpg`.
  final List<String> fotos;
}

/// Edificio con navegación interior paso a paso.
class Edificio {
  const Edificio({
    required this.id,
    required this.nombre,
    required this.lugarCampus,
    required this.entrada,
    required this.pisos,
    this.ingresos = const [],
    this.validado = false,
  });

  final String id;
  final String nombre;

  /// Nombre del lugar en `datos_campus.dart` que corresponde a este edificio.
  final String lugarCampus;

  /// Descripción de la entrada desde la que empiezan los recorridos.
  final String entrada;
  final List<Piso> pisos;

  /// Accesos del edificio con sus fotos de referencia.
  final List<Ingreso> ingresos;

  /// `false` mientras los pasos no se hayan verificado en campo.
  final bool validado;

  /// Todas las aulas del edificio, sin importar el piso.
  List<Aula> get aulas => [
        for (final piso in pisos) ...piso.aulas,
      ];

  Aula? buscarAula(String id) {
    for (final aula in aulas) {
      if (aula.id == id) return aula;
    }
    return null;
  }

  Piso? pisoDe(Aula aula) {
    for (final piso in pisos) {
      if (piso.numero == aula.pisoNumero) return piso;
    }
    return null;
  }
}
