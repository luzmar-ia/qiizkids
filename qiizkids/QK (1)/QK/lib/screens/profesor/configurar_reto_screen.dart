import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/app_state.dart';
import '../../models/mision.dart';
import '../../widgets/clay_button.dart';
import '../../widgets/clay_card.dart';

class ConfigurarRetoScreen extends StatefulWidget {
  const ConfigurarRetoScreen({super.key});

  @override
  State<ConfigurarRetoScreen> createState() => _ConfigurarRetoScreenState();
}

class _ConfigurarRetoScreenState extends State<ConfigurarRetoScreen> {
  int _step = 0; // 0 = materia, 1 = nivel, 2 = pregunta

  String _tipoPregunta = 'Opción Múltiple';
  final _tipos = ['Opción Múltiple', 'Completar el texto con palabras dadas', 'Relación'];

  String? _selectedMateriaId;
  String? _selectedNivel;
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  
  final _enunciadoCtrl = TextEditingController();
  final _opA = TextEditingController();
  final _opB = TextEditingController();
  final _opC = TextEditingController();
  final _opD = TextEditingController();
  int _correctaIndex = 0;
  
  int _duracion = 5;
  int _puntos = 50;

  final List<Pregunta> _preguntasAgregadas = [];

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    _enunciadoCtrl.dispose();
    _opA.dispose();
    _opB.dispose();
    _opC.dispose();
    _opD.dispose();
    super.dispose();
  }

  void _agregarPregunta() {
    if (!_formKey.currentState!.validate()) return;
    
    List<String> options = [];
    int correctIdx = 0;

    if (_tipoPregunta == 'Opción Múltiple') {
      options = [_opA.text.trim(), _opB.text.trim(), _opC.text.trim(), _opD.text.trim()];
      correctIdx = _correctaIndex;
    } else if (_tipoPregunta == 'Completar el texto con palabras dadas') {
      options = _opA.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      String correctWord = _opB.text.trim();
      correctIdx = options.indexOf(correctWord);
      if (correctIdx == -1 && correctWord.isNotEmpty) {
        options.add(correctWord);
        correctIdx = options.length - 1;
      }
    } else if (_tipoPregunta == 'Relación') {
      options = [
        _opA.text.trim(),
        _opB.text.trim(),
        _opC.text.trim(),
        _opD.text.trim()
      ].where((e) => e.isNotEmpty).toList();
      correctIdx = 0; // The logic in Quiz Screen will handle the relation validation
    }

    final p = Pregunta(
      enunciado: _enunciadoCtrl.text.trim(),
      tipo: _tipoPregunta,
      opciones: options,
      respuestaCorrecta: correctIdx,
    );
    
    setState(() {
      _preguntasAgregadas.add(p);
      _enunciadoCtrl.clear();
      _opA.clear();
      _opB.clear();
      _opC.clear();
      _opD.clear();
      _correctaIndex = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('¡Pregunta guardada!', style: GoogleFonts.nunito()),
        backgroundColor: QKColors.mint,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _publishReto(AppState state) {
    if (_preguntasAgregadas.isEmpty) {
      if (!_formKey.currentState!.validate()) return;
      _agregarPregunta();
    }

    final materia = state.materias
        .firstWhere((m) => m.id == _selectedMateriaId);

    final mision = Mision(
      id: 'reto_${DateTime.now().millisecondsSinceEpoch}',
      titulo: _tituloCtrl.text.trim(),
      descripcion: _descCtrl.text.trim(),
      materia: materia.nombre,
      duracionMin: _duracion,
      puntos: _puntos,
      nivel: _selectedNivel!,
      preguntas: _preguntasAgregadas,
    );

    state.publishReto(mision);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(QKRadius.card)),
        title: Text('¡Reto publicado! 🎉',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w800)),
        content: Text(
          'La misión "${mision.titulo}" con ${_preguntasAgregadas.length} pregunta(s) ya está disponible para los alumnos.',
          style: GoogleFonts.nunito(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('¡Genial!',
                style: GoogleFonts.nunito(
                    color: QKColors.mint, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: QKColors.cream,
      appBar: AppBar(
        title: Text('Configurar Reto',
            style: GoogleFonts.nunito(
                fontWeight: FontWeight.w700, color: QKColors.brown)),
        backgroundColor: QKColors.cream,
      ),
      body: Column(
        children: [
          _StepIndicator(currentStep: _step),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: [
                _Step1Materias(
                  materias: state.materias,
                  selected: _selectedMateriaId,
                  onSelect: (id) =>
                      setState(() => _selectedMateriaId = id),
                  onNext: () {
                    if (_selectedMateriaId != null) {
                      setState(() => _step = 1);
                    }
                  },
                ),
                _Step2Nivel(
                  selected: _selectedNivel,
                  duracion: _duracion,
                  puntos: _puntos,
                  onSelectNivel: (n) =>
                      setState(() => _selectedNivel = n),
                  onChangeDuracion: (v) =>
                      setState(() => _duracion = v),
                  onChangePuntos: (v) =>
                      setState(() => _puntos = v),
                  onBack: () => setState(() => _step = 0),
                  onNext: () {
                    if (_selectedNivel != null) {
                      setState(() => _step = 2);
                    }
                  },
                ),
                _Step3Pregunta(
                  formKey: _formKey,
                  tituloCtrl: _tituloCtrl,
                  descCtrl: _descCtrl,
                  enunciadoCtrl: _enunciadoCtrl,
                  opA: _opA,
                  opB: _opB,
                  opC: _opC,
                  opD: _opD,
                  correctaIndex: _correctaIndex,
                  tipoPregunta: _tipoPregunta,
                  tipos: _tipos,
                  preguntasAgregadas: _preguntasAgregadas,
                  onTipoChanged: (v) {
                    setState(() {
                      _tipoPregunta = v!;
                      _opA.clear(); _opB.clear(); _opC.clear(); _opD.clear();
                    });
                  },
                  onCorrectaChanged: (i) =>
                      setState(() => _correctaIndex = i),
                  onAddQuestion: _agregarPregunta,
                  onBack: () => setState(() => _step = 1),
                  onPublish: () => _publishReto(state),
                ),
              ][_step],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});
  static const _labels = ['Materia', 'Nivel', 'Preguntas'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: List.generate(3, (i) {
          final active = i <= currentStep;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 4,
                        decoration: BoxDecoration(
                          color: active ? QKColors.mint : QKColors.creamDark,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _labels[i],
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          color: active ? QKColors.mint : QKColors.brownLight,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < 2) const SizedBox(width: 4),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _Step1Materias extends StatelessWidget {
  final List materias;
  final String? selected;
  final ValueChanged<String> onSelect;
  final VoidCallback onNext;
  const _Step1Materias({required this.materias, required this.selected, required this.onSelect, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Selecciona la Materia', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w800, color: QKColors.brown)),
        const SizedBox(height: 6),
        Text('¿De qué tema será el reto?', style: GoogleFonts.nunito(color: QKColors.brownLight)),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.4),
          itemCount: materias.length,
          itemBuilder: (_, i) {
            final m = materias[i];
            final isSelected = m.id == selected;
            return GestureDetector(
              onTap: () {
                onSelect(m.id);
                onNext();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected ? m.colorValue.withValues(alpha: 0.15) : QKColors.white,
                  borderRadius: BorderRadius.circular(QKRadius.card),
                  border: Border.all(color: isSelected ? m.colorValue : Colors.transparent, width: 2.5),
                  boxShadow: QKShadow.card,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(m.icono, style: const TextStyle(fontSize: 30)),
                    const SizedBox(height: 8),
                    Text(m.nombre, style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: isSelected ? m.colorValue : QKColors.brown)),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _Step2Nivel extends StatelessWidget {
  final String? selected;
  final int duracion;
  final int puntos;
  final ValueChanged<String> onSelectNivel;
  final ValueChanged<int> onChangeDuracion;
  final ValueChanged<int> onChangePuntos;
  final VoidCallback onBack;
  final VoidCallback onNext;
  const _Step2Nivel({required this.selected, required this.duracion, required this.puntos, required this.onSelectNivel, required this.onChangeDuracion, required this.onChangePuntos, required this.onBack, required this.onNext});

  static const _niveles = [('Fácil', '🟢', QKColors.success), ('Normal', '🟡', QKColors.warning), ('Difícil', '🔴', Colors.red)];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Configura el Nivel', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w800, color: QKColors.brown)),
        const SizedBox(height: 16),
        ...List.generate(3, (i) {
          final (label, emoji, color) = _niveles[i];
          final isSelected = selected == label;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () {
                onSelectNivel(label);
                onNext();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? color.withValues(alpha: 0.1) : QKColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
                  boxShadow: QKShadow.card,
                ),
                child: Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 14),
                    Expanded(child: Text(label, style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 16, color: isSelected ? color : QKColors.brown))),
                    if (isSelected) Icon(Icons.check_circle_rounded, color: color),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        ClayCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Duración: $duracion min', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown)),
              Slider(value: duracion.toDouble(), min: 1, max: 30, divisions: 29, activeColor: QKColors.mint, inactiveColor: QKColors.creamDark, onChanged: (v) => onChangeDuracion(v.round())),
              const SizedBox(height: 8),
              Text('Puntos: $puntos', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown)),
              Slider(value: puntos.toDouble(), min: 10, max: 500, divisions: 49, activeColor: QKColors.warning, inactiveColor: QKColors.creamDark, onChanged: (v) => onChangePuntos(v.round())),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: ClayButton(label: '← Volver', onPressed: onBack, color: QKColors.brownLight)),
          ],
        ),
      ],
    );
  }
}

class _Step3Pregunta extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController tituloCtrl;
  final TextEditingController descCtrl;
  final TextEditingController enunciadoCtrl;
  final TextEditingController opA;
  final TextEditingController opB;
  final TextEditingController opC;
  final TextEditingController opD;
  final int correctaIndex;
  final String tipoPregunta;
  final List<String> tipos;
  final List<Pregunta> preguntasAgregadas;
  final ValueChanged<String?> onTipoChanged;
  final ValueChanged<int> onCorrectaChanged;
  final VoidCallback onAddQuestion;
  final VoidCallback onBack;
  final VoidCallback onPublish;

  const _Step3Pregunta({
    required this.formKey, required this.tituloCtrl, required this.descCtrl, required this.enunciadoCtrl, required this.opA, required this.opB, required this.opC, required this.opD, required this.correctaIndex, required this.tipoPregunta, required this.tipos, required this.preguntasAgregadas, required this.onTipoChanged, required this.onCorrectaChanged, required this.onAddQuestion, required this.onBack, required this.onPublish,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Detalles del Reto', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w800, color: QKColors.brown)),
          const SizedBox(height: 16),
          _FormField(ctrl: tituloCtrl, label: 'Título de la misión', hint: 'Ej. Exploradores del Cosmos'),
          const SizedBox(height: 12),
          _FormField(ctrl: descCtrl, label: 'Descripción corta', hint: 'Ej. Aprende sobre el sistema solar'),
          const SizedBox(height: 24),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Preguntas (${preguntasAgregadas.length})', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w800, color: QKColors.brown)),
              if (preguntasAgregadas.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: QKColors.mint, borderRadius: BorderRadius.circular(12)),
                  child: Text('${preguntasAgregadas.length} listas', style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.w700)),
                )
            ],
          ),
          const SizedBox(height: 16),

          Text('Tipo de Pregunta', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown, fontSize: 14)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: QKColors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: QKColors.creamDark, width: 2)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: tipoPregunta,
                isExpanded: true,
                items: tipos.map((e) => DropdownMenuItem(value: e, child: Text(e, style: GoogleFonts.nunito(color: QKColors.brown)))).toList(),
                onChanged: onTipoChanged,
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (tipoPregunta == 'Opción Múltiple') ...[
            _FormField(ctrl: enunciadoCtrl, label: 'Enunciado de la pregunta', hint: '¿Cuántos planetas tiene el sistema solar?', maxLines: 2),
            const SizedBox(height: 16),
            Text('Opciones de respuesta', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown)),
            Text('Selecciona cuál es la correcta ✓', style: GoogleFonts.nunito(fontSize: 12, color: QKColors.brownLight)),
            const SizedBox(height: 10),
            ...List.generate(4, (i) {
              final isCorrect = correctaIndex == i;
              final ops = [opA, opB, opC, opD];
              final letters = ['A', 'B', 'C', 'D'];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => onCorrectaChanged(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 36, height: 36,
                        decoration: BoxDecoration(color: isCorrect ? QKColors.success : QKColors.creamDark, borderRadius: BorderRadius.circular(10)),
                        child: Center(child: Text(letters[i], style: GoogleFonts.nunito(color: isCorrect ? QKColors.white : QKColors.brownLight, fontWeight: FontWeight.w800))),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: TextFormField(controller: ops[i], style: GoogleFonts.nunito(color: QKColors.brown), decoration: InputDecoration(hintText: 'Opción ${letters[i]}', hintStyle: GoogleFonts.nunito(color: QKColors.brownLight)), validator: (v) => v == null || v.isEmpty ? 'Requerido' : null)),
                  ],
                ),
              );
            }),
          ] else if (tipoPregunta == 'Completar el texto con palabras dadas') ...[
            _FormField(ctrl: enunciadoCtrl, label: 'Enunciado (Usa guiones bajos ___ para el espacio)', hint: 'El planeta rojo es ___', maxLines: 2),
            const SizedBox(height: 16),
            _FormField(ctrl: opA, label: 'Palabras dadas (Opciones separadas por coma)', hint: 'Ej: Marte, Venus, Tierra'),
            const SizedBox(height: 10),
            _FormField(ctrl: opB, label: 'Respuesta Correcta', hint: 'Ej: Marte'),
          ] else if (tipoPregunta == 'Relación') ...[
            _FormField(ctrl: enunciadoCtrl, label: 'Instrucciones para la relación', hint: 'Relaciona cada concepto con su definición', maxLines: 2),
            const SizedBox(height: 16),
            Text('Parejas a relacionar (Concepto = Definición)', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown)),
            const SizedBox(height: 10),
            _FormField(ctrl: opA, label: 'Pareja 1', hint: 'Ej: Sol = Estrella principal'),
            const SizedBox(height: 10),
            _FormField(ctrl: opB, label: 'Pareja 2', hint: 'Ej: Tierra = Tercer planeta'),
            const SizedBox(height: 10),
            _FormField(ctrl: opC, label: 'Pareja 3 (Opcional)', hint: 'Ej: Luna = Satélite natural', isRequired: false),
            const SizedBox(height: 10),
            _FormField(ctrl: opD, label: 'Pareja 4 (Opcional)', hint: 'Ej: Marte = Planeta rojo', isRequired: false),
          ],

          const SizedBox(height: 16),
          Center(
            child: TextButton.icon(
              onPressed: onAddQuestion,
              icon: const Icon(Icons.add_circle_outline, color: QKColors.mint),
              label: Text('Agregar Pregunta a la lista', style: GoogleFonts.nunito(color: QKColors.mint, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ),
          
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onBack,
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(color: QKColors.creamDark, borderRadius: BorderRadius.circular(QKRadius.button)),
                    child: Center(child: Text('← Atrás', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brownLight))),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ClayButton(
                  label: '🚀 Publicar Reto',
                  onPressed: onPublish,
                  color: QKColors.mintDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String hint;
  final int maxLines;
  final bool isRequired;

  const _FormField({
    required this.ctrl, required this.label, required this.hint, this.maxLines = 1, this.isRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: QKColors.brown, fontSize: 14)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          style: GoogleFonts.nunito(color: QKColors.brown),
          decoration: InputDecoration(hintText: hint, hintStyle: GoogleFonts.nunito(color: QKColors.brownLight)),
          validator: (v) => isRequired && (v == null || v.isEmpty) ? 'Este campo es requerido' : null,
        ),
      ],
    );
  }
}
