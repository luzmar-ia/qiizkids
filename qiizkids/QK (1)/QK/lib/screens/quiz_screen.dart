import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../core/app_state.dart';
import '../models/mision.dart';
import '../widgets/clay_card.dart';
import '../widgets/clay_button.dart';
import '../widgets/mision_card.dart';
import '../widgets/match_draw_lines.dart';
import '../widgets/avatar_pato.dart';
import '../widgets/responsive_wrapper.dart';

/// Pantalla principal de quiz interactivo.
class QuizScreen extends StatefulWidget {
  final MisionEnProceso mep;
  const QuizScreen({super.key, required this.mep});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  int _currentQ = 0;
  int? _selected;
  bool _answered = false;
  int _correctCount = 0;
  bool _finished = false;

  List<int> _shuffledDefinitions = [];

  late AnimationController _feedbackCtrl;
  late Animation<double> _feedbackAnim;

  Mision get _mision => widget.mep.mision;
  List<Pregunta> get _preguntas => _mision.preguntas;

  @override
  void initState() {
    super.initState();
    _currentQ = widget.mep.currentQ;
    _correctCount = widget.mep.correctCount;
    _feedbackCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _feedbackAnim = CurvedAnimation(
        parent: _feedbackCtrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _feedbackCtrl.dispose();
    super.dispose();
  }


  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selected = index;
      _answered = true;
      if (index == _preguntas[_currentQ].respuestaCorrecta) _correctCount++;
      widget.mep.respuestas.add(index);
    });
    _feedbackCtrl.forward(from: 0);
  }

  void _next() {
    if (_currentQ < _preguntas.length - 1) {
      setState(() {
        _currentQ++;
        _selected = null;
        _answered = false;
        _shuffledDefinitions.clear();
      });
      _feedbackCtrl.reset();
    } else {
      _finishQuiz();
    }
  }

  void _saveProgressAndExit() {
    widget.mep.currentQ = _currentQ;
    widget.mep.correctCount = _correctCount;
    if (_preguntas.isNotEmpty) {
      widget.mep.progreso = _currentQ / _preguntas.length;
    }
    context.read<AppState>().forzarUpdate();
    Navigator.pop(context);
  }

  void _finishQuiz() {
    setState(() => _finished = true);
    final state = context.read<AppState>();
    final calificacion =
        ((_correctCount / _preguntas.length) * 100).round();
    // Move to completed
    final mep = state.misionesEnProceso
        .where((e) => e.mision.id == _mision.id)
        .firstOrNull;
    if (mep != null) {
      state.completarMision(mep, calificacion, respuestas: widget.mep.respuestas);
    } else {
      state.publishCompletion(_mision, calificacion, respuestas: widget.mep.respuestas);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _ResultScreen(mision: _mision, correct: _correctCount, total: _preguntas.length);
    if (_preguntas.isEmpty) {
      return ResponsiveWrapper(
        appBar: _buildAppBar(),
        child: Center(
          child: Text(
            'Esta misión aún no tiene preguntas.',
            style: GoogleFonts.nunito(color: QKColors.brownLight),
          ),
        ),
      );
    }

    final pregunta = _preguntas[_currentQ];
    if (pregunta.tipo == 'Relación' && _shuffledDefinitions.isEmpty && pregunta.opciones.isNotEmpty) {
      _shuffledDefinitions = List.generate(pregunta.opciones.length, (i) => i)..shuffle();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _saveProgressAndExit();
      },
      child: ResponsiveWrapper(
        backgroundColor: QKColors.cream,
        appBar: _buildAppBar(),
        child: SafeArea(
          child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Mission label ──────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: QKColors.mintGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    MateriaChip(_mision.materia),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Misión: ${_mision.materia}',
                            style: GoogleFonts.nunito(
                              color: QKColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '¡Explora el pasado!',
                            style: GoogleFonts.nunito(
                              color: QKColors.white.withValues(alpha: 0.85),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Progress dots ──────────────────────────────────────
              Row(
                children: List.generate(
                  _preguntas.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 8),
                    width: i == _currentQ ? 28 : 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: i < _currentQ
                          ? QKColors.success
                          : i == _currentQ
                              ? QKColors.mint
                              : QKColors.creamDark,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: i < _currentQ
                        ? const Icon(Icons.check,
                            color: Colors.white, size: 12)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Question card ──────────────────────────────────────
              ClayCard(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: QKColors.creamDark,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: QKColors.brownLight.withValues(alpha: 0.3),
                              width: 3),
                        ),
                        child: const Center(
                          child: Icon(Icons.assignment_rounded,
                              color: QKColors.brownLight, size: 36),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        pregunta.tipo == 'Completar el texto con palabras dadas' && _answered && _selected != null
                            ? pregunta.enunciado.replaceAll('___', '[ ${pregunta.opciones[_selected!]} ]')
                            : pregunta.enunciado,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: QKColors.brown,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── Mascot hint ────────────────────────────────────────
              Row(
                children: [
                  const AvatarPato(size: 36),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: QKColors.white,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(14),
                          bottomRight: Radius.circular(14),
                          bottomLeft: Radius.circular(14),
                        ),
                        boxShadow: QKShadow.card,
                      ),
                      child: Text(
                        '¡Tú puedes hacerlo! Piensa bien...',
                        style: GoogleFonts.nunito(
                            fontSize: 12, color: QKColors.brownLight),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Options ────────────────────────────────────────────
              _buildQuestionFormat(pregunta),

              // ── Next Button ────────────────────────────────────────
              if (_answered) ...[
                const SizedBox(height: 12),
                ScaleTransition(
                  scale: _feedbackAnim,
                  child: ClayButton(
                    label: _currentQ < _preguntas.length - 1
                        ? 'Siguiente →'
                        : '¡Finalizar misión! 🏆',
                    onPressed: _next,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ));
  }

  AppBar _buildAppBar() => AppBar(
        title: Text(
          _mision.titulo,
          style: GoogleFonts.nunito(
              fontWeight: FontWeight.w700, color: QKColors.brown, fontSize: 17),
        ),
        backgroundColor: QKColors.cream,
        iconTheme: const IconThemeData(color: QKColors.brown),
      );

  Widget _buildQuestionFormat(Pregunta pregunta) {
    if (pregunta.tipo == 'Relación') {
      List<String> leftItems = [];
      List<String> rightItems = [];
      List<int> correctMapping = [];

      for (int i = 0; i < pregunta.opciones.length; i++) {
        final pair = pregunta.opciones[i].split('=');
        leftItems.add(pair[0].trim());
      }
      for (int i = 0; i < _shuffledDefinitions.length; i++) {
        final origIdx = _shuffledDefinitions[i];
        final pair = pregunta.opciones[origIdx].split('=');
        rightItems.add(pair.length > 1 ? pair[1].trim() : pair[0].trim());
      }
      for (int i = 0; i < leftItems.length; i++) {
        correctMapping.add(_shuffledDefinitions.indexOf(i));
      }

      return MatchDrawLines(
        leftItems: leftItems,
        rightItems: rightItems,
        correctMapping: correctMapping,
        isAnswered: _answered,
        onAllMatched: () {
          _selectOption(0); // Mark correct
        },
      );
    } else {
      // Usar lista de opciones normal para Múltiple y Completar Texto
      return Expanded(
        child: ListView.separated(
          itemCount: pregunta.opciones.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            return _OptionTile(
              letter: String.fromCharCode(65 + i),
              text: pregunta.opciones[i],
              isSelected: _selected == i,
              isCorrect: i == pregunta.respuestaCorrecta,
              isAnswered: _answered,
              onTap: () => _selectOption(i),
            );
          },
        ),
      );
    }
  }

}



// ─── Option tile ──────────────────────────────────────────────────────────────
class _OptionTile extends StatelessWidget {
  final String letter;
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool isAnswered;
  final VoidCallback onTap;

  const _OptionTile({
    required this.letter,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.isAnswered,
    required this.onTap,
  });

  Color get _bgColor {
    if (!isAnswered) return isSelected ? QKColors.mint.withValues(alpha: 0.1) : QKColors.white;
    if (isCorrect) return QKColors.success.withValues(alpha: 0.15);
    if (isSelected && !isCorrect) return Colors.red.withValues(alpha: 0.1);
    return QKColors.white;
  }

  Color get _borderColor {
    if (!isAnswered) return isSelected ? QKColors.mint : Colors.transparent;
    if (isCorrect) return QKColors.success;
    if (isSelected && !isCorrect) return Colors.red;
    return Colors.transparent;
  }

  Color get _letterBg {
    if (!isAnswered) return isSelected ? QKColors.mint : QKColors.creamDark;
    if (isCorrect) return QKColors.success;
    if (isSelected && !isCorrect) return Colors.red;
    return QKColors.creamDark;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(QKRadius.card),
        border: Border.all(color: _borderColor, width: 2),
        boxShadow: QKShadow.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(QKRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(QKRadius.card),
          onTap: isAnswered ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _letterBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: GoogleFonts.nunito(
                        color: QKColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: QKColors.brown,
                    ),
                  ),
                ),
                if (isAnswered && isCorrect)
                  const Icon(Icons.check_circle_rounded,
                      color: QKColors.success, size: 22),
                if (isAnswered && isSelected && !isCorrect)
                  const Icon(Icons.cancel_rounded,
                      color: Colors.red, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Result Screen ────────────────────────────────────────────────────────────
class _ResultScreen extends StatelessWidget {
  final Mision mision;
  final int correct;
  final int total;

  const _ResultScreen({
    required this.mision,
    required this.correct,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? ((correct / total) * 100).round() : 0;
    final isPerfect = pct == 100;
    final emoji = pct >= 80 ? '🏆' : pct >= 60 ? '⭐' : '📚';

    return ResponsiveWrapper(
      backgroundColor: QKColors.cream,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 80)),
              const SizedBox(height: 16),
              Text(
                isPerfect ? '¡Perfecto! 🌟' : pct >= 80 ? '¡Excelente!' : '¡Sigue practicando!',
                style: GoogleFonts.nunito(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: QKColors.brown,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$correct de $total respuestas correctas',
                style: GoogleFonts.nunito(
                    color: QKColors.brownLight, fontSize: 16),
              ),
              const SizedBox(height: 32),
              ClayCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _ResultRow(label: 'Puntuación', value: '$pct%',
                        color: pct >= 80 ? QKColors.success : QKColors.warning),
                    const Divider(height: 20),
                    _ResultRow(label: 'Puntos ganados',
                        value: '+${mision.puntos}', color: QKColors.mint),
                    const Divider(height: 20),
                    _ResultRow(label: 'Misión',
                        value: mision.nivel, color: QKColors.brown),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ClayButton(
                label: '¡Volver al inicio!',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ResultRow({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.nunito(color: QKColors.brownLight, fontSize: 15)),
        Text(value, style: GoogleFonts.nunito(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
      ],
    );
  }
}
