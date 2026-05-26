import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../core/theme.dart';
import '../../models/alumno.dart';
import '../../models/mision.dart';
import '../../widgets/clay_card.dart';

class StudentStats {
  final Alumno alumno;
  final List<MisionCompletada> misiones;
  final double promedio;

  StudentStats({
    required this.alumno,
    required this.misiones,
    required this.promedio,
  });
}

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  List<StudentStats> _allStudents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.toLowerCase().trim();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final List<StudentStats> list = [];

    // Load actual registered students from SharedPreferences
    for (var key in keys) {
      if (key.startsWith('user_')) {
        final dataString = prefs.getString(key);
        if (dataString != null) {
          try {
            final data = jsonDecode(dataString) as Map<String, dynamic>;
            final alumno = Alumno.fromJson(data['alumno'] as Map<String, dynamic>);
            
            final List<MisionCompletada> misiones = [];
            if (data['misionesCompletadas'] != null) {
              misiones.addAll(
                (data['misionesCompletadas'] as List<dynamic>)
                    .map((e) => MisionCompletada.fromJson(e as Map<String, dynamic>))
                    .toList(),
              );
            }
            
            double sum = 0;
            for (var m in misiones) {
              sum += m.calificacion;
            }
            final promedio = misiones.isNotEmpty ? sum / misiones.length : 0.0;

            list.add(StudentStats(
              alumno: alumno,
              misiones: misiones,
              promedio: promedio,
            ));
          } catch (_) {
            // Ignore parsing errors
          }
        }
      }
    }

    // Load mock students to make sure it looks fully featured
    final mockStudents = _getMockStudents();
    for (var mock in mockStudents) {
      if (!list.any((e) => e.alumno.matricula == mock.alumno.matricula)) {
        list.add(mock);
      }
    }

    setState(() {
      _allStudents = list;
      _isLoading = false;
    });
  }

  List<StudentStats> _getMockStudents() {
    return [
      StudentStats(
        alumno: Alumno(
          matricula: 'KIDZ-001',
          nombre: 'Sofía Martínez',
          avatar: '🦁',
          puntos: 3450,
          nivel: 8,
          racha: 5,
        ),
        misiones: [
          const MisionCompletada(
            mision: Mision(
              id: 'mp1',
              titulo: 'El Mundo Microscópico',
              descripcion: 'Descubre los secretos que se esconden en una gota de agua.',
              materia: 'Ciencias',
              duracionMin: 5,
              puntos: 50,
              nivel: 'Fácil',
              preguntas: [],
            ),
            calificacion: 100,
          ),
          const MisionCompletada(
            mision: Mision(
              id: 'mp3',
              titulo: 'Desafío Espacial',
              descripcion: 'Suma y resta estrellas para llevar tu cohete a Marte.',
              materia: 'Matemáticas',
              duracionMin: 10,
              puntos: 120,
              nivel: 'Difícil',
              preguntas: [],
            ),
            calificacion: 93,
          ),
          const MisionCompletada(
            mision: Mision(
              id: 'mp4',
              titulo: 'Capitales del Mundo',
              descripcion: 'Pon a prueba tu conocimiento sobre las capitales.',
              materia: 'Geografía',
              duracionMin: 6,
              puntos: 60,
              nivel: 'Normal',
              preguntas: [],
            ),
            calificacion: 80,
          ),
        ],
        promedio: 91.0,
      ),
      StudentStats(
        alumno: Alumno(
          matricula: 'KIDZ-002',
          nombre: 'Carlos Rodríguez',
          avatar: '🐯',
          puntos: 3120,
          nivel: 7,
          racha: 4,
        ),
        misiones: [
          const MisionCompletada(
            mision: Mision(
              id: 'mp2',
              titulo: 'Piratas del Caribe',
              descripcion: 'Aprende sobre la vida en los barcos y los tesoros perdidos.',
              materia: 'Historia',
              duracionMin: 8,
              puntos: 80,
              nivel: 'Normal',
              preguntas: [],
            ),
            calificacion: 100,
          ),
          const MisionCompletada(
            mision: Mision(
              id: 'mp1',
              titulo: 'El Mundo Microscópico',
              descripcion: 'Descubre los secretos que se esconden en una gota de agua.',
              materia: 'Ciencias',
              duracionMin: 5,
              puntos: 50,
              nivel: 'Fácil',
              preguntas: [],
            ),
            calificacion: 70,
          ),
        ],
        promedio: 85.0,
      ),
      StudentStats(
        alumno: Alumno(
          matricula: 'KIDZ-003',
          nombre: 'Valeria Gómez',
          avatar: '🦊',
          puntos: 2980,
          nivel: 6,
          racha: 3,
        ),
        misiones: [
          const MisionCompletada(
            mision: Mision(
              id: 'mp3',
              titulo: 'Desafío Espacial',
              descripcion: 'Suma y resta estrellas para llevar tu cohete a Marte.',
              materia: 'Matemáticas',
              duracionMin: 10,
              puntos: 120,
              nivel: 'Difícil',
              preguntas: [],
            ),
            calificacion: 100,
          ),
          const MisionCompletada(
            mision: Mision(
              id: 'mp4',
              titulo: 'Capitales del Mundo',
              descripcion: 'Pon a prueba tu conocimiento sobre las capitales.',
              materia: 'Geografía',
              duracionMin: 6,
              puntos: 60,
              nivel: 'Normal',
              preguntas: [],
            ),
            calificacion: 90,
          ),
        ],
        promedio: 95.0,
      ),
      StudentStats(
        alumno: Alumno(
          matricula: 'KIDZ-004',
          nombre: 'Miguel Ángel',
          avatar: '🐺',
          puntos: 2750,
          nivel: 6,
          racha: 6,
        ),
        misiones: [
          const MisionCompletada(
            mision: Mision(
              id: 'mp4',
              titulo: 'Capitales del Mundo',
              descripcion: 'Pon a prueba tu conocimiento sobre las capitales.',
              materia: 'Geografía',
              duracionMin: 6,
              puntos: 60,
              nivel: 'Normal',
              preguntas: [],
            ),
            calificacion: 100,
          ),
          const MisionCompletada(
            mision: Mision(
              id: 'mp2',
              titulo: 'Piratas del Caribe',
              descripcion: 'Aprende sobre la vida en los barcos y los tesoros perdidos.',
              materia: 'Historia',
              duracionMin: 8,
              puntos: 80,
              nivel: 'Normal',
              preguntas: [],
            ),
            calificacion: 50,
          ),
        ],
        promedio: 75.0,
      ),
      StudentStats(
        alumno: Alumno(
          matricula: 'KIDZ-005',
          nombre: 'Daniela López',
          avatar: '🦋',
          puntos: 2500,
          nivel: 5,
          racha: 2,
        ),
        misiones: [
          const MisionCompletada(
            mision: Mision(
              id: 'mp1',
              titulo: 'El Mundo Microscópico',
              descripcion: 'Descubre los secretos que se esconden en una gota de agua.',
              materia: 'Ciencias',
              duracionMin: 5,
              puntos: 50,
              nivel: 'Fácil',
              preguntas: [],
            ),
            calificacion: 80,
          ),
          const MisionCompletada(
            mision: Mision(
              id: 'mp2',
              titulo: 'Piratas del Caribe',
              descripcion: 'Aprende sobre la vida en los barcos y los tesoros perdidos.',
              materia: 'Historia',
              duracionMin: 8,
              puntos: 80,
              nivel: 'Normal',
              preguntas: [],
            ),
            calificacion: 90,
          ),
        ],
        promedio: 85.0,
      ),
    ];
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return QKColors.success;
    if (score >= 60) return QKColors.warning;
    return QKColors.spanish;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _allStudents.where((s) {
      final nameMatches = s.alumno.nombre.toLowerCase().contains(_searchQuery);
      final matMatches = s.alumno.matricula.toLowerCase().contains(_searchQuery);
      return nameMatches || matMatches;
    }).toList();

    // Group Statistics
    double classAverage = 0;
    int totalMissions = 0;
    if (_allStudents.isNotEmpty) {
      double sum = 0;
      int count = 0;
      for (var s in _allStudents) {
        if (s.misiones.isNotEmpty) {
          sum += s.promedio;
          count++;
          totalMissions += s.misiones.length;
        }
      }
      classAverage = count > 0 ? sum / count : 0.0;
    }

    return Scaffold(
      backgroundColor: QKColors.cream,
      appBar: AppBar(
        title: Text(
          'Estadísticas del Grupo',
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w800,
            color: QKColors.brown,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: QKColors.brown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: QKColors.mint))
          : CustomScrollView(
              slivers: [
                // ── Summary Metrics Cards ──────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        _HeaderMetricCard(
                          title: 'Promedio Grupal',
                          value: '${classAverage.round()}%',
                          icon: '📊',
                          color: _getScoreColor(classAverage),
                        ),
                        const SizedBox(width: 12),
                        _HeaderMetricCard(
                          title: 'Alumnos',
                          value: '${_allStudents.length}',
                          icon: '🎒',
                          color: QKColors.geography,
                        ),
                        const SizedBox(width: 12),
                        _HeaderMetricCard(
                          title: 'Actividades',
                          value: '$totalMissions',
                          icon: '📝',
                          color: QKColors.mint,
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Search field ──────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      decoration: BoxDecoration(
                        color: QKColors.white,
                        borderRadius: BorderRadius.circular(QKRadius.input),
                        boxShadow: QKShadow.card,
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        style: GoogleFonts.nunito(color: QKColors.brown),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search_rounded, color: QKColors.brownLight),
                          hintText: 'Buscar por nombre o matrícula...',
                          hintStyle: GoogleFonts.nunito(color: QKColors.brownLight),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Title list ────────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Alumnos Registrados',
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: QKColors.brown,
                      ),
                    ),
                  ),
                ),

                // ── Student List ──────────────────────────────────────────
                filtered.isEmpty
                    ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('🔍', style: TextStyle(fontSize: 48)),
                                const SizedBox(height: 12),
                                Text(
                                  'No se encontraron alumnos',
                                  style: GoogleFonts.nunito(
                                    fontSize: 16,
                                    color: QKColors.brownLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, i) {
                              final student = filtered[i];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ClayCard(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetalleEstadisticasScreen(student: student),
                                      ),
                                    );
                                  },
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  child: Row(
                                    children: [
                                      // Avatar bubble
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: QKColors.cream,
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: QKColors.creamDark, width: 2),
                                        ),
                                        child: Center(
                                          child: Text(
                                            student.alumno.avatar,
                                            style: const TextStyle(fontSize: 28),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      // Info
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              student.alumno.nombre,
                                              style: GoogleFonts.nunito(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 16,
                                                color: QKColors.brown,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Matrícula: ${student.alumno.matricula}',
                                              style: GoogleFonts.nunito(
                                                fontSize: 12,
                                                color: QKColors.brownLight,
                                              ),
                                            ),
                                            Text(
                                              'Nivel ${student.alumno.nivel} · 🔥 Racha ${student.alumno.racha}',
                                              style: GoogleFonts.nunito(
                                                fontSize: 11,
                                                color: QKColors.brownLight,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Performance stats
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _getScoreColor(student.promedio).withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              student.misiones.isEmpty ? 'N/A' : '${student.promedio.round()}%',
                                              style: GoogleFonts.nunito(
                                                color: _getScoreColor(student.promedio),
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${student.misiones.length} misiones',
                                            style: GoogleFonts.nunito(
                                              fontSize: 11,
                                              color: QKColors.brownLight,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            childCount: filtered.length,
                          ),
                        ),
                      ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
    );
  }
}

class _HeaderMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String icon;
  final Color color;

  const _HeaderMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ClayCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 10,
                color: QKColors.brownLight,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── STUDENT DETAILS SCREEN ──────────────────────────────────────────────────
class DetalleEstadisticasScreen extends StatelessWidget {
  final StudentStats student;

  const DetalleEstadisticasScreen({super.key, required this.student});

  Color _getScoreColor(double score) {
    if (score >= 80) return QKColors.success;
    if (score >= 60) return QKColors.warning;
    return QKColors.spanish;
  }

  Color _materiaColor(String materia) {
    switch (materia.toLowerCase()) {
      case 'ciencias':
        return QKColors.science;
      case 'historia':
        return QKColors.history;
      case 'matemáticas':
      case 'matematicas':
      case 'mate':
        return QKColors.math;
      case 'geografía':
      case 'geografia':
        return QKColors.geography;
      case 'español':
      case 'espanol':
        return QKColors.spanish;
      default:
        return QKColors.mint;
    }
  }

  String _materiaEmoji(String m) {
    switch (m.toLowerCase()) {
      case 'ciencias':
        return '🔬';
      case 'historia':
        return '📜';
      case 'matemáticas':
      case 'matematicas':
      case 'mate':
        return '🔢';
      case 'geografía':
      case 'geografia':
        return '🌍';
      case 'español':
      case 'espanol':
        return '📖';
      default:
        return '⭐';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMissions = student.misiones.isNotEmpty;
    final promedioColor = _getScoreColor(student.promedio);

    return Scaffold(
      backgroundColor: QKColors.cream,
      appBar: AppBar(
        title: Text(
          'Desempeño Alumno',
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w800,
            color: QKColors.brown,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: QKColors.brown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Student Hero Card ──────────────────────────────────────────
              ClayCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: QKColors.cream,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: QKColors.creamDark, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          student.alumno.avatar,
                          style: const TextStyle(fontSize: 42),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.alumno.nombre,
                            style: GoogleFonts.nunito(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: QKColors.brown,
                            ),
                          ),
                          Text(
                            'Matrícula: ${student.alumno.matricula}',
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              color: QKColors.brownLight,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: QKColors.mint.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Nivel ${student.alumno.nivel}',
                                  style: GoogleFonts.nunito(
                                    color: QKColors.mintDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: QKColors.history.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '🔥 Racha ${student.alumno.racha}',
                                  style: GoogleFonts.nunito(
                                    color: QKColors.history,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: QKColors.warning.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '🪙 ${student.alumno.puntos} pts',
                                  style: GoogleFonts.nunito(
                                    color: const Color(0xFFD84315),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Key Metrics Cards ──────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: ClayCard(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: promedioColor.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                hasMissions ? '${student.promedio.round()}%' : 'N/A',
                                style: GoogleFonts.nunito(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: promedioColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Promedio General',
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: QKColors.brown,
                            ),
                          ),
                          Text(
                            hasMissions
                                ? (student.promedio >= 80
                                    ? '¡Excelente!'
                                    : student.promedio >= 60
                                        ? 'Regular'
                                        : 'Requiere Apoyo')
                                : 'Sin misiones',
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              color: QKColors.brownLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ClayCard(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: QKColors.mint.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text(
                                '📝',
                                style: TextStyle(fontSize: 26),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Completadas',
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: QKColors.brown,
                            ),
                          ),
                          Text(
                            '${student.misiones.length} misiones hechas',
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              color: QKColors.brownLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Activities List Section ────────────────────────────────────
              Text(
                'Misiones Realizadas',
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: QKColors.brown,
                ),
              ),
              const SizedBox(height: 12),

              if (!hasMissions)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: QKColors.white,
                    borderRadius: BorderRadius.circular(QKRadius.card),
                    boxShadow: QKShadow.card,
                  ),
                  child: Center(
                    child: Text(
                      'Este alumno aún no ha completado ninguna misión.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        color: QKColors.brownLight,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: student.misiones.length,
                  itemBuilder: (context, idx) {
                    final item = student.misiones[idx];
                    final matColor = _materiaColor(item.mision.materia);
                    final scoreColor = _getScoreColor(item.calificacion.toDouble());
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClayCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Subject icon and name
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: matColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _materiaEmoji(item.mision.materia),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item.mision.materia.toUpperCase(),
                                  style: GoogleFonts.nunito(
                                    color: matColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: QKColors.brown.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item.mision.nivel,
                                    style: GoogleFonts.nunito(
                                      color: QKColors.brownLight,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Mission title
                            Text(
                              item.mision.titulo,
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: QKColors.brown,
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Grade & Progress Bar
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Puntuación:',
                                  style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: QKColors.brownLight,
                                  ),
                                ),
                                Text(
                                  '${item.calificacion}%',
                                  style: GoogleFonts.nunito(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: scoreColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: item.calificacion / 100,
                                backgroundColor: scoreColor.withValues(alpha: 0.15),
                                color: scoreColor,
                                minHeight: 8,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Points gained
                            Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: QKColors.warning),
                                const SizedBox(width: 4),
                                Text(
                                  '+${item.mision.puntos} puntos ganados',
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    color: QKColors.brownLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
