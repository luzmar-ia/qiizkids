import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../core/app_state.dart';
import '../models/alumno.dart';
import '../widgets/clay_button.dart';
import '../widgets/avatar_pato.dart';
import 'alumno/alumno_dashboard.dart';
import 'profesor/profesor_dashboard.dart';
import '../widgets/responsive_wrapper.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _matriculaCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  
  bool _showPass = false;
  bool _loading = false;
  int _roleIndex = 0; // 0 for Alumno, 1 for Maestro

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _matriculaCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final state = context.read<AppState>();
    final matricula = _matriculaCtrl.text.trim();

    // Check if account already exists
    final existingRole = await state.roleForMatricula(matricula);
    if (!mounted) return;
    if (existingRole != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Ya existe una cuenta con esa matrícula. Inicia sesión.',
            style: GoogleFonts.nunito(),
          ),
          backgroundColor: QKColors.spanish,
        ),
      );
      return;
    }

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final role = _roleIndex == 0 ? 'alumno' : 'profesor';

    // Persist credentials
    await state.saveCredentials(
      matricula: matricula,
      password: _passCtrl.text,
      role: role,
      nombre: _nombreCtrl.text.trim(),
    );
    if (!mounted) return;

    if (_roleIndex == 0) {
      // Registrar Alumno
      final alumno = Alumno(
        matricula: matricula,
        nombre: _nombreCtrl.text.trim(),
      );
      await state.login('alumno', alumno: alumno);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AlumnoDashboard()),
        (route) => false,
      );
    } else {
      // Registrar Profesor
      await state.login('profesor');
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const ProfesorDashboard()),
        (route) => false,
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      backgroundColor: const Color(0xFFF5F0E8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: QKColors.brown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──────────────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      const AvatarPato(size: 90, customAvatar: true),
                      const SizedBox(height: 16),
                      Text(
                        '¡Únete a QuizKidz!',
                        style: GoogleFonts.nunito(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: QKColors.brown,
                        ),
                      ),
                      Text(
                        'Mr Quack te está esperando',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: QKColors.brownLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // ── Rol Selector ───────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _RoleCard(
                        title: 'Alumno',
                        icon: '🎒',
                        isSelected: _roleIndex == 0,
                        onTap: () => setState(() => _roleIndex = 0),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RoleCard(
                        title: 'Maestro',
                        icon: '🧑‍🏫',
                        isSelected: _roleIndex == 1,
                        onTap: () => setState(() {
                          _roleIndex = 1;
                          if (!_matriculaCtrl.text.toUpperCase().startsWith('PROF-')) {
                            _matriculaCtrl.text = 'PROF-';
                          }
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Formulario ─────────────────────────────────────────
                Text(
                  'Nombre Completo',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700, color: QKColors.brown),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nombreCtrl,
                  style: GoogleFonts.nunito(color: QKColors.brown),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.person_rounded, color: QKColors.brownLight),
                    hintText: 'Ej. Juan Pérez',
                    hintStyle: GoogleFonts.nunito(color: QKColors.brownLight),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                ),
                const SizedBox(height: 16),

                Text(
                  _roleIndex == 0 ? 'Matrícula Escolar' : 'ID Docente',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700, color: QKColors.brown),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _matriculaCtrl,
                  style: GoogleFonts.nunito(color: QKColors.brown),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.badge_rounded, color: QKColors.brownLight),
                    hintText: _roleIndex == 0 ? 'Ej. KIDZ-2024' : 'Ej. PROF-001',
                    hintStyle: GoogleFonts.nunito(color: QKColors.brownLight),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                ),
                const SizedBox(height: 16),

                Text(
                  'Crea una contraseña',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700, color: QKColors.brown),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: !_showPass,
                  style: GoogleFonts.nunito(color: QKColors.brown),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_rounded, color: QKColors.brownLight),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showPass ? Icons.visibility_off : Icons.visibility,
                        color: QKColors.brownLight,
                      ),
                      onPressed: () => setState(() => _showPass = !_showPass),
                    ),
                    hintText: '••••••••',
                    hintStyle: GoogleFonts.nunito(color: QKColors.brownLight),
                  ),
                  validator: (v) => v == null || v.length < 4 ? 'Mínimo 4 caracteres' : null,
                ),
                const SizedBox(height: 32),

                // ── Botón Registro ─────────────────────────────────────
                _loading
                    ? const Center(child: CircularProgressIndicator(color: QKColors.mint))
                    : ClayButton(
                        label: '✨ Crear mi cuenta',
                        onPressed: _register,
                      ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? QKColors.mint.withValues(alpha: 0.15) : QKColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? QKColors.mint : QKColors.creamDark,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.nunito(
                color: isSelected ? QKColors.mintDark : QKColors.brownLight,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
