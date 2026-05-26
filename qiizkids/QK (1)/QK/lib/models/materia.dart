import 'package:flutter/material.dart';

/// Modelo de una Materia/Asignatura.
class Materia {
  final String id;
  final String nombre;
  final String icono;
  final int color; // 0xFFRRGGBB

  const Materia({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.color,
  });

  Color get colorValue => Color(color);
}
