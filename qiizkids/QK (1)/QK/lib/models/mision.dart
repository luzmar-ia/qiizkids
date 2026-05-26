/// Modelo de una Misión/Reto educativo.
class Mision {
  final String id;
  final String titulo;
  final String descripcion;
  final String materia;
  final int duracionMin;
  final int puntos;
  final String nivel;
  final List<Pregunta> preguntas;

  const Mision({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.materia,
    required this.duracionMin,
    required this.puntos,
    required this.nivel,
    required this.preguntas,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'descripcion': descripcion,
        'materia': materia,
        'duracionMin': duracionMin,
        'puntos': puntos,
        'nivel': nivel,
        'preguntas': preguntas.map((e) => e.toJson()).toList(),
      };

  factory Mision.fromJson(Map<String, dynamic> json) {
    return Mision(
      id: json['id'] as String? ?? '',
      titulo: json['titulo'] as String? ?? '',
      descripcion: json['descripcion'] as String? ?? '',
      materia: json['materia'] as String? ?? '',
      duracionMin: json['duracionMin'] as int? ?? 0,
      puntos: json['puntos'] as int? ?? 0,
      nivel: json['nivel'] as String? ?? '',
      preguntas: (json['preguntas'] as List<dynamic>?)
              ?.map((e) => Pregunta.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

/// Una pregunta dentro de una misión.
class Pregunta {
  final String enunciado;
  final List<String> opciones;
  final int respuestaCorrecta;
  final String tipo;

  const Pregunta({
    required this.enunciado,
    required this.opciones,
    required this.respuestaCorrecta,
    this.tipo = 'Opción Múltiple',
  });

  Map<String, dynamic> toJson() => {
        'enunciado': enunciado,
        'opciones': opciones,
        'respuestaCorrecta': respuestaCorrecta,
        'tipo': tipo,
      };

  factory Pregunta.fromJson(Map<String, dynamic> json) {
    return Pregunta(
      enunciado: json['enunciado'] as String? ?? '',
      opciones: (json['opciones'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      respuestaCorrecta: json['respuestaCorrecta'] as int? ?? 0,
      tipo: json['tipo'] as String? ?? 'Opción Múltiple',
    );
  }
}

/// Misión que está siendo realizada actualmente.
class MisionEnProceso {
  final Mision mision;
  double progreso;
  int minutosRestantes;
  int currentQ;
  int correctCount;
  List<int> respuestas;

  MisionEnProceso({
    required this.mision,
    required this.progreso,
    required this.minutosRestantes,
    this.currentQ = 0,
    this.correctCount = 0,
    List<int>? respuestas,
  }) : respuestas = respuestas ?? [];

  Map<String, dynamic> toJson() => {
        'mision': mision.toJson(),
        'progreso': progreso,
        'minutosRestantes': minutosRestantes,
        'currentQ': currentQ,
        'correctCount': correctCount,
        'respuestas': respuestas,
      };

  factory MisionEnProceso.fromJson(Map<String, dynamic> json) {
    return MisionEnProceso(
      mision: Mision.fromJson(json['mision'] as Map<String, dynamic>),
      progreso: (json['progreso'] as num?)?.toDouble() ?? 0.0,
      minutosRestantes: json['minutosRestantes'] as int? ?? 0,
      currentQ: json['currentQ'] as int? ?? 0,
      correctCount: json['correctCount'] as int? ?? 0,
      respuestas: (json['respuestas'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
    );
  }
}

/// Misión ya finalizada con resultado.
class MisionCompletada {
  final Mision mision;
  final int calificacion;
  final String? distintivo;
  final String? tiempoEmpleado;
  final List<int> respuestas;

  const MisionCompletada({
    required this.mision,
    required this.calificacion,
    this.distintivo,
    this.tiempoEmpleado,
    this.respuestas = const [],
  });

  Map<String, dynamic> toJson() => {
        'mision': mision.toJson(),
        'calificacion': calificacion,
        'distintivo': distintivo,
        'tiempoEmpleado': tiempoEmpleado,
        'respuestas': respuestas,
      };

  factory MisionCompletada.fromJson(Map<String, dynamic> json) {
    return MisionCompletada(
      mision: Mision.fromJson(json['mision'] as Map<String, dynamic>),
      calificacion: json['calificacion'] as int? ?? 0,
      distintivo: json['distintivo'] as String?,
      tiempoEmpleado: json['tiempoEmpleado'] as String?,
      respuestas: (json['respuestas'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
    );
  }
}

/// Entrada en el ranking global.
class RankingEntry {
  final String nombre;
  final int puntos;
  final String avatar;
  final String materia;

  const RankingEntry({
    required this.nombre,
    required this.puntos,
    required this.avatar,
    required this.materia,
  });

  Map<String, dynamic> toJson() => {
        'nombre': nombre,
        'puntos': puntos,
        'avatar': avatar,
        'materia': materia,
      };

  factory RankingEntry.fromJson(Map<String, dynamic> json) {
    return RankingEntry(
      nombre: json['nombre'] as String? ?? '',
      puntos: json['puntos'] as int? ?? 0,
      avatar: json['avatar'] as String? ?? '',
      materia: json['materia'] as String? ?? '',
    );
  }
}
