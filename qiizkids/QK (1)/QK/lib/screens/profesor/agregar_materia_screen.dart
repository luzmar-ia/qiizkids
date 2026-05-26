import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/app_state.dart';
import '../../models/materia.dart';
import '../../widgets/clay_button.dart';

class AgregarMateriaScreen extends StatefulWidget {
  const AgregarMateriaScreen({super.key});

  @override
  State<AgregarMateriaScreen> createState() => _AgregarMateriaScreenState();
}

class _AgregarMateriaScreenState extends State<AgregarMateriaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  int _selectedColor = 0xFF4DB6AC;
  String _selectedEmoji = '📚';

  static const _colorOptions = [
    0xFF4DB6AC, 0xFFFF8A65, 0xFFAB47BC, 0xFF42A5F5,
    0xFFEF5350, 0xFF66BB6A, 0xFFFFCA28, 0xFF78909C,
    0xFFEC407A, 0xFF26A69A,
  ];

  static const _emojiOptions = [
    '📚', '🔬', '📜', '🌍', '🔢', '🎨', '🎵', '💻',
    '⭐', '🚀', '🌿', '🦁', '🏺', '🎭', '🏋️', '🍎',
  ];

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  void _save(AppState state) {
    if (!_formKey.currentState!.validate()) return;
    final materia = Materia(
      id: 'mat_${DateTime.now().millisecondsSinceEpoch}',
      nombre: _nombreCtrl.text.trim(),
      icono: _selectedEmoji,
      color: _selectedColor,
    );
    state.addMateria(materia);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Materia "${materia.nombre}" creada ✅',
            style: GoogleFonts.nunito()),
        backgroundColor: QKColors.success,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();

    return Scaffold(
      backgroundColor: QKColors.cream,
      appBar: AppBar(
        title: Text('Agregar Materia',
            style: GoogleFonts.nunito(
                fontWeight: FontWeight.w700, color: QKColors.brown)),
        backgroundColor: QKColors.cream,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Preview ──────────────────────────────────────────
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Color(_selectedColor).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                        color: Color(_selectedColor), width: 2.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_selectedEmoji,
                          style: const TextStyle(fontSize: 36)),
                      Text(
                        _nombreCtrl.text.isEmpty
                            ? 'Materia'
                            : _nombreCtrl.text,
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(_selectedColor),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Nombre ───────────────────────────────────────────
              Text('Nombre de la Materia',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700, color: QKColors.brown)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nombreCtrl,
                style: GoogleFonts.nunito(color: QKColors.brown),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Ej. Física, Química, Inglés...',
                  hintStyle:
                      GoogleFonts.nunito(color: QKColors.brownLight),
                  prefixIcon: const Icon(Icons.book_rounded,
                      color: QKColors.brownLight),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nombre requerido' : null,
              ),
              const SizedBox(height: 20),

              // ── Emoji ────────────────────────────────────────────
              Text('Selecciona un Ícono',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700, color: QKColors.brown)),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1,
                ),
                itemCount: _emojiOptions.length,
                itemBuilder: (_, i) {
                  final emoji = _emojiOptions[i];
                  final isSelected = emoji == _selectedEmoji;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedEmoji = emoji),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Color(_selectedColor).withValues(alpha: 0.15)
                            : QKColors.creamDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Color(_selectedColor)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child:
                            Text(emoji, style: const TextStyle(fontSize: 20)),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // ── Color ────────────────────────────────────────────
              Text('Selecciona un Color',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700, color: QKColors.brown)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _colorOptions.map((c) {
                  final isSelected = c == _selectedColor;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: QKColors.brown, width: 3)
                            : null,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                    color: Color(c).withValues(alpha: 0.5),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3))
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 18)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              ClayButton(
                label: '✅ Guardar Materia',
                onPressed: () => _save(state),
                color: Color(_selectedColor),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
