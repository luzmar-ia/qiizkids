import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/app_state.dart';
import '../../widgets/mision_card.dart';
import '../../widgets/avatar_pato.dart';
import '../quiz_screen.dart';

class EnProcesoTab extends StatelessWidget {
  const EnProcesoTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final misiones = state.misionesEnProceso;

    return CustomScrollView(
      slivers: [
        // ── Banner ────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Misiones',
                        style: GoogleFonts.nunito(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: QKColors.brown,
                        ),
                      ),
                      Text(
                        '¡Sigue así, casi lo logras!',
                        style: GoogleFonts.nunito(
                          color: QKColors.brownLight,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const AvatarPato(size: 50),
              ],
            ),
          ),
        ),

        // ── Empty ─────────────────────────────────────────────────────
        if (misiones.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Column(
                  children: [
                    const Text('📭', style: TextStyle(fontSize: 60)),
                    const SizedBox(height: 12),
                    Text(
                      'No tienes misiones en proceso.\n¡Comienza una ahora!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        color: QKColors.brownLight,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // ── List ──────────────────────────────────────────────────────
        if (MediaQuery.of(context).size.width > 650)
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 12,
              childAspectRatio: 2.6,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final mep = misiones[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: MisionEnProcesoCard(
                    mep: mep,
                    onContinuar: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(mep: mep),
                        ),
                      ).then((_) {
                        state.forzarUpdate();
                      });
                    },
                  ),
                );
              },
              childCount: misiones.length,
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final mep = misiones[i];
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: MisionEnProcesoCard(
                    mep: mep,
                    onContinuar: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(mep: mep),
                        ),
                      ).then((_) {
                        state.forzarUpdate();
                      });
                    },
                  ),
                );
              },
              childCount: misiones.length,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
