import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../models/mision.dart';
import 'clay_card.dart';
import 'clay_button.dart';

/// Color de chip por materia.
Color _materiaColor(String materia) {
  switch (materia.toLowerCase()) {
    case 'ciencias':
      return QKColors.science;
    case 'historia':
      return QKColors.history;
    case 'matemáticas':
    case 'matematicas':
    case 'mate':
      return QKColors.math;
    case 'geografía':
    case 'geografia':
      return QKColors.geography;
    case 'español':
    case 'espanol':
      return QKColors.spanish;
    default:
      return QKColors.mint;
  }
}

/// Chip de categoría/materia.
class MateriaChip extends StatelessWidget {
  final String materia;
  const MateriaChip(this.materia, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = _materiaColor(materia);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(QKRadius.chip),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        materia.toUpperCase(),
        style: GoogleFonts.nunito(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// Tarjeta de misión pendiente.
class MisionPendienteCard extends StatelessWidget {
  final Mision mision;
  final VoidCallback? onBegin;

  const MisionPendienteCard({
    super.key,
    required this.mision,
    this.onBegin,
  });

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SubjectIcon(materia: mision.materia),
              MateriaChip(mision.materia),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            mision.titulo,
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: QKColors.brown,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mision.descripcion,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: QKColors.brownLight,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: QKColors.brownLight),
              const SizedBox(width: 4),
              Text(
                '${mision.duracionMin} min',
                style: GoogleFonts.nunito(
                    fontSize: 13, color: QKColors.brownLight),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.star, size: 14, color: QKColors.brownLight),
              const SizedBox(width: 4),
              Text(
                '${mision.puntos} pts',
                style: GoogleFonts.nunito(
                    fontSize: 13, color: QKColors.brownLight),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClayButton(label: 'Comenzar Misión ✨', onPressed: onBegin, height: 46),
        ],
      ),
    );
  }
}

/// Tarjeta de misión en proceso con barra de progreso.
class MisionEnProcesoCard extends StatelessWidget {
  final MisionEnProceso mep;
  final VoidCallback? onContinuar;

  const MisionEnProcesoCard({
    super.key,
    required this.mep,
    this.onContinuar,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (mep.progreso * 100).round();
    final color = _materiaColor(mep.mision.materia);
    return ClayCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    MateriaChip(mep.mision.materia),
                    const Spacer(),
                    Text(
                      '$pct%',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        color: color,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  mep.mision.titulo,
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: QKColors.brown,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: mep.progreso,
                    backgroundColor: color.withValues(alpha: 0.15),
                    color: color,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.schedule,
                        size: 13, color: QKColors.brownLight),
                    const SizedBox(width: 4),
                    Text(
                      '${mep.minutosRestantes} min restante${mep.minutosRestantes != 1 ? 's' : ''}',
                      style: GoogleFonts.nunito(
                          fontSize: 12, color: QKColors.brownLight),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClayButton(
            label: 'Continuar',
            onPressed: onContinuar,
            width: 100,
            height: 40,
            fontSize: 13,
          ),
        ],
      ),
    );
  }
}

/// Ícono de materia con fondo de color.
class _SubjectIcon extends StatelessWidget {
  final String materia;
  const _SubjectIcon({required this.materia});

  String get _emoji {
    switch (materia.toLowerCase()) {
      case 'ciencias':
        return '🔬';
      case 'historia':
        return '📜';
      case 'matemáticas':
      case 'matematicas':
      case 'mate':
        return '🔢';
      case 'geografía':
      case 'geografia':
        return '🌍';
      case 'español':
        return '📖';
      default:
        return '⭐';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _materiaColor(materia);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(child: Text(_emoji, style: const TextStyle(fontSize: 22))),
    );
  }
}
