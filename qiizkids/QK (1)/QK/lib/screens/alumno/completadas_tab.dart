import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/app_state.dart';
import '../../models/mision.dart';
import '../../widgets/clay_card.dart';
import '../../widgets/mision_card.dart';
import '../../widgets/avatar_pato.dart';

class CompletadasTab extends StatelessWidget {
  const CompletadasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final completadas = state.misionesCompletadas;
    final total = completadas.length;
    final puntos = state.totalPuntos + 1250;
    final racha = state.currentAlumno?.racha ?? 5;

    return CustomScrollView(
      slivers: [
        // ── Achievement Banner ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: ClayCard(
              color: const Color(0xFFE8F5E9),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    '¡Increíble trabajo!',
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: QKColors.brown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Has completado todas tus misiones de hoy. ¡Mira tus medallas y sellos ganados!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: QKColors.brownLight,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const AvatarPato(size: 56),
                ],
              ),
            ),
          ),
        ),

        // ── Stats Grid ─────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 650;
                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isWide ? 2.5 : 2.2,
                  children: [
                    _StatCell(label: 'Misiones', value: '$total'),
                    _StatCell(label: 'Puntos', value: '$puntos'),
                    _StatCell(
                        label: 'Precisión',
                        value: '${_avgScore(completadas)}%',
                        valueColor: QKColors.mint),
                    _StatCell(
                        label: 'Racha',
                        value: '$racha',
                        valueColor: QKColors.history),
                  ],
                );
              },
            ),
          ),
        ),

        // ── Honor Roll Title ───────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text(
              '🏆 Historial de Honor',
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: QKColors.history,
              ),
            ),
          ),
        ),

        // ── Completed List ─────────────────────────────────────────────
        if (completadas.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Text(
                  '¡Completa misiones para verlas aquí!',
                  style: GoogleFonts.nunito(
                      color: QKColors.brownLight, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),

        if (MediaQuery.of(context).size.width > 650)
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 12,
              childAspectRatio: 4.0,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final mc = completadas[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: _CompletadaCard(mc: mc),
                );
              },
              childCount: completadas.length,
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final mc = completadas[i];
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: _CompletadaCard(mc: mc),
                );
              },
              childCount: completadas.length,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  int _avgScore(List<MisionCompletada> list) {
    if (list.isEmpty) return 0;
    return (list.fold(0, (s, m) => s + m.calificacion) / list.length).round();
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatCell({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: valueColor ?? QKColors.brown,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 12,
              color: QKColors.brownLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletadaCard extends StatelessWidget {
  final MisionCompletada mc;
  const _CompletadaCard({required this.mc});

  @override
  Widget build(BuildContext context) {
    final hasDistintivo = mc.distintivo != null;
    final hasTime = mc.tiempoEmpleado != null;

    return ClayCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: QKColors.mint.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Icon(Icons.check_circle_rounded,
                  color: QKColors.mint, size: 26),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mc.mision.titulo,
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: QKColors.brown,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    MateriaChip(mc.mision.materia),
                    const SizedBox(width: 8),
                    if (hasDistintivo)
                      _Badge(
                          label: '⭐ ${mc.distintivo!}',
                          color: QKColors.warning),
                    if (hasTime)
                      _Badge(
                          label: '⏱ ${mc.tiempoEmpleado!}',
                          color: QKColors.brownLight),
                    if (!hasDistintivo && !hasTime)
                      _Badge(
                          label: '✅ ${mc.calificacion}%',
                          color: QKColors.success),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _ReviewButton(onTap: () {
            showDialog(
              context: context,
              builder: (_) => _RevisarDialog(mc: mc),
            );
          }),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(
            fontSize: 11, color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ReviewButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ReviewButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: QKColors.mint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'Revisar',
          style: GoogleFonts.nunito(
            color: QKColors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _RevisarDialog extends StatelessWidget {
  final MisionCompletada mc;
  const _RevisarDialog({required this.mc});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: QKColors.cream, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Revisión', style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800, color: QKColors.brown)),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: mc.mision.preguntas.length,
                itemBuilder: (_, i) {
                  final p = mc.mision.preguntas[i];
                  final resIdx = i < mc.respuestas.length ? mc.respuestas[i] : -1;
                  final isCorrect = resIdx == p.respuestaCorrecta;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: QKColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isCorrect ? QKColors.success : Colors.red, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.enunciado, style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown)),
                        const SizedBox(height: 4),
                        if (p.tipo == 'Relación') ...[
                          Text(isCorrect ? '¡Uniste todas las parejas correctamente!' : 'No se completaron las parejas.',
                            style: GoogleFonts.nunito(color: isCorrect ? QKColors.success : Colors.red, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('Parejas correctas:\n${p.opciones.map((o) => '• ${o.replaceAll('=', ' → ')}').join('\n')}',
                            style: GoogleFonts.nunito(color: QKColors.success, fontWeight: FontWeight.w600, fontSize: 13)),
                        ] else ...[
                          Text('Tu respuesta: ${resIdx >= 0 && resIdx < p.opciones.length ? p.opciones[resIdx] : 'Ninguna'}',
                            style: GoogleFonts.nunito(color: isCorrect ? QKColors.success : Colors.red, fontWeight: FontWeight.w600)),
                          if (!isCorrect && p.respuestaCorrecta < p.opciones.length)
                            Text('Correcta: ${p.opciones[p.respuestaCorrecta]}',
                              style: GoogleFonts.nunito(color: QKColors.success, fontWeight: FontWeight.w600)),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cerrar', style: GoogleFonts.nunito(color: QKColors.mint, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}