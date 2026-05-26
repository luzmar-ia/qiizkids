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


  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      backgroundColor: const Color(0xFFF5F0E8),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Mascot header ──────────────────────────────────────────
              const SizedBox(height: 16),
              SizedBox(
                height: 150,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    const Positioned(
                      bottom: 0,
                      child: AvatarPato(size: 120, customAvatar: true),
                    ),
                    Positioned(
                      top: 0,
                      right: 40,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: QKColors.brown,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          '¡Hola! Soy Mr Quack',
                          style: GoogleFonts.nunito(
                            color: QKColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Login Card ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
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
                        // Title
                        Center(
                          child: Text(
                            'QuizKidz',
                            style: GoogleFonts.nunito(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: QKColors.brown,
                            ),
                          ),
                        ),
                        Center(
                          child: Text(
                            'Inicia sesión en tu aventura',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              color: QKColors.brownLight,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ── Matrícula ──────────────────────────────────
                        Text(
                          'Matrícula o ID Docente',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w700,
                            color: QKColors.brown,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _matriculaCtrl,
                          style: GoogleFonts.nunito(color: QKColors.brown),
                          onChanged: (v) => setState((){}),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.badge_rounded,
                                color: QKColors.brownLight),
                            hintText: 'Ej. KIDZ-2024 o PROF-001',
                            hintStyle:
                                GoogleFonts.nunito(color: QKColors.brownLight),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Campo requerido'
                              : null,
                        ),
                        if (_matriculaCtrl.text.trim().toUpperCase().startsWith('PROF') || _matriculaCtrl.text.trim().toUpperCase().startsWith('KIDZ')) ...[
                          const SizedBox(height: 8),
                          Text(
                            _matriculaCtrl.text.trim().toUpperCase().startsWith('PROF')
                                ? 'Identificado como: 🧑‍🏫 MAESTRO'
                                : 'Identificado como: 🎒 ALUMNO',
                            style: GoogleFonts.nunito(
                              color: QKColors.mintDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),

                        // ── Contraseña ─────────────────────────────────
                        Text(
                          'Contraseña',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w700,
                            color: QKColors.brown,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: !_showPass,
                          style: GoogleFonts.nunito(color: QKColors.brown),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_rounded,
                                color: QKColors.brownLight),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showPass
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: QKColors.brownLight,
                              ),
                              onPressed: () =>
                                  setState(() => _showPass = !_showPass),
                            ),
                            hintText: '••••••••',
                            hintStyle:
                                GoogleFonts.nunito(color: QKColors.brownLight),
                          ),
                          validator: (v) => v == null || v.length < 4
                              ? 'Mínimo 4 caracteres'
                              : null,
                        ),
                        const SizedBox(height: 24),

                        // ── CTA ────────────────────────────────────────
                        _loading
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: QKColors.mint))
                            : ClayButton(
                                label: '🚀  ¡Vamos a Empezar!',
                                onPressed: _login,
                              ),
                        const SizedBox(height: 16),

                        // ── Forgot + Register ──────────────────────────
                        Center(
                          child: TextButton(
                            onPressed: () {},
                            child: Text(
                              '¿Olvidaste tu contraseña?',
                              style: GoogleFonts.nunito(
                                color: QKColors.brownLight,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                'O ÚNETE AHORA',
                                style: GoogleFonts.nunito(
                                  color: QKColors.brownLight,
                                  fontSize: 11,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _RegisterButton(onTap: () {}),
                      ],
                    ),
                  ),
                ),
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
