import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/app_state.dart';
import '../../widgets/clay_card.dart';
import '../../widgets/mision_card.dart';
import '../../widgets/avatar_pato.dart';
import '../quiz_screen.dart';

class PendientesTab extends StatelessWidget {
  const PendientesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final misiones = state.misionesPendientes;

    return CustomScrollView(
      slivers: [
        // ── Welcome Banner ─────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: ClayCard(
              color: const Color(0xFFE8F5E9),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¡Hola Explorador! 👋',
                          style: GoogleFonts.nunito(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: QKColors.brown,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mr Quack te ha preparado misiones increíbles. ¡Vamos a aprender juntos!',
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            color: QKColors.brownLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      const AvatarPato(size: 56),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: QKColors.mint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '¡Dale!',
                          style: GoogleFonts.nunito(
                            color: QKColors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Section Title ──────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                const Icon(Icons.assignment_rounded,
                    color: QKColors.mint, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Misiones Pendientes',
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: QKColors.brown,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: QKColors.mint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${misiones.length}',
                    style: GoogleFonts.nunito(
                      color: QKColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Empty state ────────────────────────────────────────────────
        if (misiones.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Column(
                  children: [
                    const Text('🎉', style: TextStyle(fontSize: 60)),
                    const SizedBox(height: 12),
                    Text(
                      '¡No hay misiones pendientes!\n¡Eres increíble!',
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

        // ── Mission List ───────────────────────────────────────────────
        if (MediaQuery.of(context).size.width > 650)
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 12,
              childAspectRatio: 2.6,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final mision = misiones[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: MisionPendienteCard(
                    mision: mision,
                    onBegin: () {
                      state.addMisionEnProceso(mision);
                      final mep = state.misionesEnProceso.last;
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
              (context, index) {
                final mision = misiones[index];
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: MisionPendienteCard(
                    mision: mision,
                    onBegin: () {
                      state.addMisionEnProceso(mision);
                      final mep = state.misionesEnProceso.last;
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
