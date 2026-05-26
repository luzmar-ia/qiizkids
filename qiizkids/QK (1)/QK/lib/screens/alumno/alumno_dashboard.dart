import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/app_state.dart';
import '../../screens/login_screen.dart';
import 'pendientes_tab.dart';
import 'en_proceso_tab.dart';
import 'completadas_tab.dart';
import 'tienda_tab.dart';
import '../../widgets/avatar_pato.dart';
import '../../widgets/responsive_wrapper.dart';

class AlumnoDashboard extends StatefulWidget {
  const AlumnoDashboard({super.key});

  @override
  State<AlumnoDashboard> createState() => _AlumnoDashboardState();
}

class _AlumnoDashboardState extends State<AlumnoDashboard> {
  int _currentIndex = 0;

  static const _tabs = [
    PendientesTab(),
    EnProcesoTab(),
    CompletadasTab(),
    TiendaTab(),
  ];

  static const _labels = ['Pendientes', 'En Proceso', 'Completadas', 'Tienda'];
  static const _icons = [
    Icons.assignment_outlined,
    Icons.autorenew_rounded,
    Icons.check_circle_outline_rounded,
    Icons.storefront_rounded,
  ];
  static const _activeIcons = [
    Icons.assignment_rounded,
    Icons.autorenew_rounded,
    Icons.check_circle_rounded,
    Icons.storefront_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final alumno = state.currentAlumno;

    return ResponsiveWrapper(
      backgroundColor: QKColors.cream,
      appBar: AppBar(
        backgroundColor: QKColors.cream,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'QuizKidz',
          style: GoogleFonts.nunito(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: QKColors.mint,
          ),
        ),
        actions: [
          // ── Coins ──────────────────────────────────────────────────────
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: QKColors.mint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: QKColors.mint.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Text('💰', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  '${alumno?.puntos ?? state.totalPuntos + 1250}',
                  style: GoogleFonts.nunito(
                    color: QKColors.mint,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // ── Avatar ─────────────────────────────────────────────────────
          GestureDetector(
            onTap: () => _showProfileMenu(context, state),
            child: const Padding(
              padding: EdgeInsets.only(right: 12),
              child: AvatarPato(size: 38),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: QKColors.white,
          boxShadow: QKShadow.navBar,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ClipRRect(
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            items: List.generate(
              4,
              (i) => BottomNavigationBarItem(
                icon: Icon(_icons[i], size: 22),
                activeIcon: Icon(_activeIcons[i], size: 24),
                label: _labels[i],
              ),
            ),
          ),
        ),
      ),
      child: IndexedStack(index: _currentIndex, children: _tabs),
    );
  }

  void _showProfileMenu(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: QKColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AvatarPato(size: 60),
            const SizedBox(height: 8),
            Text(
              state.currentAlumno?.nombre ?? 'Explorador',
              style: GoogleFonts.nunito(
                  fontSize: 22, fontWeight: FontWeight.w800),
            ),
            Text(
              state.currentAlumno?.matricula ?? '',
              style: GoogleFonts.nunito(
                  color: QKColors.brownLight, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading:
                  const Icon(Icons.logout_rounded, color: Colors.redAccent),
              title: Text('Cerrar sesión',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700,
                      color: Colors.redAccent)),
              onTap: () {
                state.logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
