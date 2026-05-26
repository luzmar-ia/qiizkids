import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/app_state.dart';
import '../../screens/login_screen.dart';
import 'configurar_reto_screen.dart';
import 'agregar_materia_screen.dart';
import 'ranking_screen.dart';
import 'estadisticas_screen.dart';
import '../../widgets/responsive_wrapper.dart';

class ProfesorDashboard extends StatelessWidget {
  const ProfesorDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return ResponsiveWrapper(
      backgroundColor: QKColors.cream,
      child: CustomScrollView(
        slivers: [
          // ── App bar ──────────────────────────────────────────────────
          SliverAppBar(
            automaticallyImplyLeading: false,
            floating: true,
            backgroundColor: QKColors.cream,
            title: Text(
              'QuizKidz',
              style: GoogleFonts.nunito(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: QKColors.mint,
              ),
            ),
            actions: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: QKColors.brown.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.school_rounded,
                        color: QKColors.brown, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Profesor',
                      style: GoogleFonts.nunito(
                        color: QKColors.brown,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.logout_rounded,
                    color: QKColors.brownLight),
                onPressed: () {
                  state.logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                },
              ),
            ],
          ),

          // ── Hero Banner ───────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4DB6AC), Color(0xFF00897B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(QKRadius.card),
                  boxShadow: QKShadow.button,
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Hola, Maestro! 👋',
                            style: GoogleFonts.nunito(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: QKColors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Crea retos increíbles para tus alumnos y observa su progreso.',
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              color: QKColors.white.withValues(alpha: 0.9),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _StatPill(
                            label: '${state.misionesPendientes.length} misiones activas',
                            icon: Icons.assignment_rounded,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text('🎓', style: TextStyle(fontSize: 64)),
                  ],
                ),
              ),
            ),
          ),

          // ── Quick Stats ───────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _QuickStatCard(
                    value: '${state.misionesPendientes.length}',
                    label: 'Pendientes',
                    icon: Icons.pending_actions_rounded,
                    color: QKColors.mint,
                  ),
                  const SizedBox(width: 12),
                  _QuickStatCard(
                    value: '${state.misionesCompletadas.length}',
                    label: 'Completadas',
                    icon: Icons.check_circle_rounded,
                    color: QKColors.success,
                  ),
                  const SizedBox(width: 12),
                  _QuickStatCard(
                    value: '${state.ranking.length}',
                    label: 'Alumnos',
                    icon: Icons.people_rounded,
                    color: QKColors.geography,
                  ),
                ],
              ),
            ),
          ),

          // ── Main Actions ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                '⚡ Acciones Rápidas',
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: QKColors.brown,
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 650 ? 4 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: MediaQuery.of(context).size.width > 650 ? 1.3 : 1.05,
              ),
              delegate: SliverChildListDelegate([
                _ActionCard(
                  emoji: '🎯',
                  label: 'Configurar\nReto',
                  subtitle: 'Crea nuevas misiones',
                  color: QKColors.mint,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ConfigurarRetoScreen()),
                  ),
                ),
                _ActionCard(
                  emoji: '📚',
                  label: 'Agregar\nMateria',
                  subtitle: 'Nueva categoría',
                  color: QKColors.history,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AgregarMateriaScreen()),
                  ),
                ),
                _ActionCard(
                  emoji: '🏆',
                  label: 'Ranking\nCompleto',
                  subtitle: 'Ver clasificación',
                  color: QKColors.math,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const RankingScreen()),
                  ),
                ),
                _ActionCard(
                  emoji: '📊',
                  label: 'Estadísticas',
                  subtitle: 'Ver reportes',
                  color: QKColors.geography,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EstadisticasScreen()),
                  ),
                ),
              ]),
            ),
          ),

          // ── Recent Missions ───────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                '📋 Misiones Recientes',
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: QKColors.brown,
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
                childAspectRatio: 3.8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final m = state.misionesPendientes[
                      (state.misionesPendientes.length - 1 - i)
                          .clamp(0, state.misionesPendientes.length - 1)];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: _MiniMisionTile(mision: m),
                  );
                },
                childCount: state.misionesPendientes.length.clamp(0, 3),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final m = state.misionesPendientes[
                      (state.misionesPendientes.length - 1 - i)
                          .clamp(0, state.misionesPendientes.length - 1)];
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: _MiniMisionTile(mision: m),
                  );
                },
                childCount: state.misionesPendientes.length.clamp(0, 3),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final IconData icon;
  const _StatPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: QKColors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: QKColors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.nunito(
              color: QKColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _QuickStatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: QKColors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: QKShadow.card,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.nunito(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 11,
                color: QKColors.brownLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.emoji,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: QKColors.white,
      borderRadius: BorderRadius.circular(QKRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(QKRadius.card),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QKRadius.card),
            boxShadow: QKShadow.card,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(emoji,
                      style: const TextStyle(fontSize: 26)),
                ),
              ),
              const Spacer(),
              Text(
                label,
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: QKColors.brown,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.nunito(
                    fontSize: 11, color: QKColors.brownLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniMisionTile extends StatelessWidget {
  final dynamic mision;
  const _MiniMisionTile({required this.mision});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: QKColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: QKShadow.card,
      ),
      child: Row(
        children: [
          Text(_materiaEmoji(mision.materia),
              style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mision.titulo,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    color: QKColors.brown,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${mision.materia} · ${mision.puntos} pts · ${mision.nivel}',
                  style: GoogleFonts.nunito(
                      fontSize: 12, color: QKColors.brownLight),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: QKColors.mint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Activa',
              style: GoogleFonts.nunito(
                color: QKColors.mint,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _materiaEmoji(String m) {
    switch (m.toLowerCase()) {
      case 'ciencias':
        return '🔬';
      case 'historia':
        return '📜';
      case 'matemáticas':
      case 'matematicas':
        return '🔢';
      case 'geografía':
      case 'geografia':
        return '🌍';
      default:
        return '⭐';
    }
  }
}
