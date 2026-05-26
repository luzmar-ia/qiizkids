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
import 'signup_screen.dart';
import '../widgets/responsive_wrapper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _matriculaCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showPass = false;
  // int _roleIndex = 0; // Role selector removed
  bool _loading = false;

  @override
  void dispose() {
    _matriculaCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final matricula = _matriculaCtrl.text.trim();
    final password = _passCtrl.text;
    final matriculaUpper = matricula.toUpperCase();

    // Basic prefix format check
    if (!matriculaUpper.startsWith('PROF') && !matriculaUpper.startsWith('KIDZ')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Matrícula inválida. Debe iniciar con PROF o KIDZ.',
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

    final state = context.read<AppState>();

    // ── Validate credentials ───────────────────────────────────────────────
    final isValid = await state.verifyCredentials(matricula, password);
    if (!mounted) return;

    if (!isValid) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Matrícula o contraseña incorrectos. ¿Ya creaste tu cuenta?',
            style: GoogleFonts.nunito(),
          ),
          backgroundColor: QKColors.spanish,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    // ── Retrieve stored role and nombre ────────────────────────────────────
    final storedRole = await state.roleForMatricula(matricula);
    final storedNombre = await state.nombreForMatricula(matricula);
    if (!mounted) return;

    if (storedRole == 'alumno') {
      final alumno = Alumno(
        matricula: matricula,
        nombre: storedNombre ?? 'Explorador',
      );
      await state.login('alumno', alumno: alumno);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AlumnoDashboard()),
      );
    } else if (storedRole == 'profesor') {
      await state.login('profesor');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProfesorDashboard()),
      );
    } else {
      // Unexpected state
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error al iniciar sesión. Intenta de nuevo.',
            style: GoogleFonts.nunito(),
          ),
          backgroundColor: QKColors.spanish,
        ),
      );
    }
  }


  // Widget reutilizable: el formulario de login
  Widget _buildLoginForm() {
    return Container(
      decoration: BoxDecoration(
        color: QKColors.white,
        borderRadius: BorderRadius.circular(QKRadius.card),
        boxShadow: QKShadow.card,
      ),
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text('QuizKidz',
                style: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w800, color: QKColors.brown)),
            ),
            Center(
              child: Text('Inicia sesión en tu aventura',
                style: GoogleFonts.nunito(fontSize: 14, color: QKColors.brownLight)),
            ),
            const SizedBox(height: 20),
            Text('Matrícula o ID Docente',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _matriculaCtrl,
              style: GoogleFonts.nunito(color: QKColors.brown),
              onChanged: (v) => setState((){}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.badge_rounded, color: QKColors.brownLight),
                hintText: 'Ej. KIDZ-2024 o PROF-001',
                hintStyle: GoogleFonts.nunito(color: QKColors.brownLight),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Campo requerido' : null,
            ),
            if (_matriculaCtrl.text.trim().toUpperCase().startsWith('PROF') ||
                _matriculaCtrl.text.trim().toUpperCase().startsWith('KIDZ')) ...[
              const SizedBox(height: 8),
              Text(
                _matriculaCtrl.text.trim().toUpperCase().startsWith('PROF')
                    ? 'Identificado como: 🧑‍🏫 MAESTRO'
                    : 'Identificado como: 🎒 ALUMNO',
                style: GoogleFonts.nunito(color: QKColors.mintDark, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            Text('Contraseña',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _passCtrl,
              obscureText: !_showPass,
              style: GoogleFonts.nunito(color: QKColors.brown),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_rounded, color: QKColors.brownLight),
                suffixIcon: IconButton(
                  icon: Icon(_showPass ? Icons.visibility_off : Icons.visibility, color: QKColors.brownLight),
                  onPressed: () => setState(() => _showPass = !_showPass),
                ),
                hintText: '••••••••',
                hintStyle: GoogleFonts.nunito(color: QKColors.brownLight),
              ),
              validator: (v) => v == null || v.length < 4 ? 'Mínimo 4 caracteres' : null,
            ),
            const SizedBox(height: 24),
            _loading
                ? const Center(child: CircularProgressIndicator(color: QKColors.mint))
                : ClayButton(label: '🚀  ¡Vamos a Empezar!', onPressed: _login),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () {},
                child: Text('¿Olvidaste tu contraseña?',
                  style: GoogleFonts.nunito(color: QKColors.brownLight, fontSize: 13)),
              ),
            ),
            Row(children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text('O ÚNETE AHORA',
                  style: GoogleFonts.nunito(color: QKColors.brownLight, fontSize: 11, letterSpacing: 0.8)),
              ),
              const Expanded(child: Divider()),
            ]),
            const SizedBox(height: 12),
            _RegisterButton(onTap: () {}),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 650;

    if (isWide) {
      // ── Desktop: Panel izquierdo (branding) + Panel derecho (form) ──
      return Scaffold(
        backgroundColor: const Color(0xFFF5F0E8),
        body: Row(
          children: [
            // Panel izquierdo: Branding
            Expanded(
              child: Container(
                color: const Color(0xFFF0ECE0),
                child: Stack(
                  children: [
                    // Iconos decorativos flotantes
                    const Positioned(top: 80, left: 60,
                      child: Opacity(opacity: 0.18, child: Icon(Icons.school_rounded, size: 72, color: QKColors.brown))),
                    const Positioned(top: 160, right: 50,
                      child: Opacity(opacity: 0.15, child: Icon(Icons.rocket_launch_rounded, size: 56, color: QKColors.brown))),
                    const Positioned(bottom: 160, left: 50,
                      child: Opacity(opacity: 0.15, child: Icon(Icons.lightbulb_rounded, size: 60, color: QKColors.brown))),
                    const Positioned(bottom: 80, right: 60,
                      child: Opacity(opacity: 0.15, child: Icon(Icons.palette_rounded, size: 56, color: QKColors.brown))),
                    // Contenido central
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Mascota con burbuja
                            Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                const AvatarPato(size: 180, customAvatar: true),
                                Positioned(
                                  top: -10, right: -60,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: QKColors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: QKShadow.card,
                                    ),
                                    child: Text('¡Hola, amigo!',
                                      style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            Text('¡Bienvenido a\nQuizKidz!',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.nunito(
                                fontSize: 36, fontWeight: FontWeight.w900, color: QKColors.mintDark, height: 1.2)),
                            const SizedBox(height: 12),
                            Text('Aprender es divertido con Sir Quack.\n¿Estás listo para tu próxima misión?',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.nunito(fontSize: 15, color: QKColors.brownLight, height: 1.5)),
                            const SizedBox(height: 28),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                              decoration: BoxDecoration(
                                color: QKColors.mint,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: QKShadow.button,
                              ),
                              child: Text('🚀 ¡COMENZAR!',
                                style: GoogleFonts.nunito(
                                  color: QKColors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Panel derecho: Formulario de login
            Container(
              width: 420,
              color: const Color(0xFFF5F0E8),
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: _buildLoginForm(),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ── Móvil: layout vertical original ─────────────────────────────
    return ResponsiveWrapper(
      backgroundColor: const Color(0xFFF5F0E8),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16),
              SizedBox(
                height: 150,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    const Positioned(bottom: 0, child: AvatarPato(size: 120, customAvatar: true)),
                    Positioned(
                      top: 0, right: 40,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: QKColors.brown,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        child: Text('¡Hola! Soy Mr Quack',
                          style: GoogleFonts.nunito(color: QKColors.white, fontWeight: FontWeight.w700, fontSize: 11)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildLoginForm(),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}



class _RegisterButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RegisterButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
      },
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: QKColors.white,
          borderRadius: BorderRadius.circular(QKRadius.button),
          border: Border.all(color: QKColors.creamDark, width: 2),
          boxShadow: QKShadow.card,
        ),
        child: Center(
          child: Text(
            'Crear cuenta nueva',
            style: GoogleFonts.nunito(
              color: QKColors.brown,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
