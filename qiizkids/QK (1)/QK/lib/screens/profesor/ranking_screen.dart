import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/app_state.dart';
import '../../models/mision.dart';
import '../../widgets/clay_card.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  String _filterMateria = 'Todos';

  static const _materias = [
    'Todos', 'Ciencias', 'Historia', 'Matemáticas', 'Geografía', 'Español'
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final ranking = state.ranking;
    List<RankingEntry> filtered = _filterMateria == 'Todos'
        ? List<RankingEntry>.from(ranking)
        : ranking.where((r) => r.materia == _filterMateria).toList();
    
    // Sort descending by points
    filtered.sort((a, b) => b.puntos.compareTo(a.puntos));

    return Scaffold(
      backgroundColor: QKColors.cream,
      appBar: AppBar(
        title: Text('🏆 Ranking Completo',
            style: GoogleFonts.nunito(
                fontWeight: FontWeight.w800, color: QKColors.brown)),
        backgroundColor: QKColors.cream,
      ),
      body: CustomScrollView(
        slivers: [
          // ── Podium (top 3) ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClayCard(
                color: const Color(0xFFFFF8E1),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      '🥇 Podio de Campeones',
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: QKColors.brown,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (filtered.length >= 3)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // 2nd place
                          _PodiumPlace(
                            entry: filtered[1],
                            place: 2,
                            height: 80,
                            medal: '🥈',
                            color: const Color(0xFFB0BEC5),
                          ),
                          // 1st place
                          _PodiumPlace(
                            entry: filtered[0],
                            place: 1,
                            height: 110,
                            medal: '🥇',
                            color: const Color(0xFFFFD700),
                          ),
                          // 3rd place
                          _PodiumPlace(
                            entry: filtered[2],
                            place: 3,
                            height: 60,
                            medal: '🥉',
                            color: const Color(0xFFCD7F32),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          // ── Filter Chips ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _materias.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final m = _materias[i];
                  final isSelected = _filterMateria == m;
                  return GestureDetector(
                    onTap: () => setState(() => _filterMateria = m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? QKColors.mint : QKColors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: QKShadow.card,
                      ),
                      child: Text(
                        m,
                        style: GoogleFonts.nunito(
                          color: isSelected
                              ? QKColors.white
                              : QKColors.brownLight,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ── Full List ─────────────────────────────────────────────
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final entry = filtered[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 5),
                  child: _RankingTile(
                    entry: entry,
                    position: i + 1,
                  ),
                );
              },
              childCount: filtered.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  final RankingEntry entry;
  final int place;
  final double height;
  final String medal;
  final Color color;

  const _PodiumPlace({
    required this.entry,
    required this.place,
    required this.height,
    required this.medal,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(entry.avatar, style: const TextStyle(fontSize: 32)),
        const SizedBox(height: 4),
        Text(
          entry.nombre.split(' ')[0],
          style: GoogleFonts.nunito(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: QKColors.brown,
          ),
        ),
        Text(
          '${entry.puntos} pts',
          style: GoogleFonts.nunito(
            fontSize: 11,
            color: QKColors.brownLight,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 70,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.25),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
            border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(medal, style: const TextStyle(fontSize: 24)),
              Text(
                '$place°',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800,
                  color: color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RankingTile extends StatelessWidget {
  final RankingEntry entry;
  final int position;

  const _RankingTile({required this.entry, required this.position});

  Color get _posColor {
    if (position == 1) return const Color(0xFFFFD700);
    if (position == 2) return const Color(0xFFB0BEC5);
    if (position == 3) return const Color(0xFFCD7F32);
    return QKColors.brownLight;
  }

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Position
          SizedBox(
            width: 32,
            child: Text(
              '#$position',
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.w800,
                color: _posColor,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 12),
          // Avatar
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: QKColors.mint.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child:
                  Text(entry.avatar, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          // Name + materia
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.nombre,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    color: QKColors.brown,
                    fontSize: 15,
                  ),
                ),
                Text(
                  entry.materia,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: QKColors.brownLight,
                  ),
                ),
              ],
            ),
          ),
          // Points
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.puntos}',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800,
                  color: QKColors.mint,
                  fontSize: 18,
                ),
              ),
              Text(
                'pts',
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  color: QKColors.brownLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
