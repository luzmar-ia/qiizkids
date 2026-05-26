/// Modelo de un Alumno registrado.
class Alumno {
  final String matricula;
  final String nombre;
  final String avatar;
  int puntos;
  int nivel;
  int racha;
  String? ropaActiva;
  String? fondoActivo;
  List<String> itemsComprados;

  Alumno({
    required this.matricula,
    required this.nombre,
    this.avatar = '🦆',
    this.puntos = 1250,
    this.nivel = 5,
    this.racha = 5,
    this.ropaActiva,
    this.fondoActivo,
    List<String>? itemsComprados,
  }) : itemsComprados = itemsComprados ?? [];

  Map<String, dynamic> toJson() => {
        'matricula': matricula,
        'nombre': nombre,
        'avatar': avatar,
        'puntos': puntos,
        'nivel': nivel,
        'racha': racha,
        'ropaActiva': ropaActiva,
        'fondoActivo': fondoActivo,
        'itemsComprados': itemsComprados,
      };

  factory Alumno.fromJson(Map<String, dynamic> json) {
    return Alumno(
      matricula: json['matricula'] as String? ?? 'KIDZ-000',
      nombre: json['nombre'] as String? ?? 'Explorador',
      avatar: json['avatar'] as String? ?? '🦆',
      puntos: json['puntos'] as int? ?? 1250,
      nivel: json['nivel'] as int? ?? 5,
      racha: json['racha'] as int? ?? 5,
      ropaActiva: json['ropaActiva'] as String?,
      fondoActivo: json['fondoActivo'] as String?,
      itemsComprados: (json['itemsComprados'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
  }
}
