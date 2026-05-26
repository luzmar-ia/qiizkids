import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mision.dart';
import '../models/alumno.dart';
import '../models/materia.dart';

/// Gestor de estado global para QuizKidz (simula persistencia en memoria).
class AppState extends ChangeNotifier {
  // ── Auth ──────────────────────────────────────────────────────────────────
  Alumno? currentAlumno;
  String? currentRole; // 'alumno' | 'profesor'
  bool get isLoggedIn => currentAlumno != null || currentRole == 'profesor';

  // ── Credential helpers ────────────────────────────────────────────────────
  /// Saves credentials for a new account. Call during registration.
  Future<void> saveCredentials({
    required String matricula,
    required String password,
    required String role,
    String? nombre,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'creds_${matricula.trim().toUpperCase()}';
    final creds = <String, dynamic>{
      'matricula': matricula.trim(),
      'password': password,
      'role': role,
      'nombre': nombre,
    };
    await prefs.setString(key, jsonEncode(creds));
  }

  /// Returns the stored credential map for [matricula], or null if not found.
  Future<Map<String, dynamic>?> _loadCredentials(String matricula) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('creds_${matricula.trim().toUpperCase()}');
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  /// Returns true if [matricula] + [password] match stored credentials.
  Future<bool> verifyCredentials(String matricula, String password) async {
    final creds = await _loadCredentials(matricula);
    if (creds == null) return false;
    return creds['password'] == password;
  }

  /// Returns the role stored for [matricula], or null if not found.
  Future<String?> roleForMatricula(String matricula) async {
    final creds = await _loadCredentials(matricula);
    return creds?['role'] as String?;
  }

  /// Returns the nombre stored for [matricula], or null if not found.
  Future<String?> nombreForMatricula(String matricula) async {
    final creds = await _loadCredentials(matricula);
    return creds?['nombre'] as String?;
  }

  Future<void> login(String role, {Alumno? alumno}) async {
    currentRole = role;
    currentAlumno = alumno;
    if (role == 'alumno' && alumno != null) {
      await loadUserData(alumno.matricula);
    } else {
      notifyListeners();
    }
  }

  void logout() {
    currentAlumno = null;
    currentRole = null;
    misionesEnProceso.clear();
    misionesCompletadas.clear();
    notifyListeners();
  }

  Future<void> saveUserData() async {
    if (currentAlumno == null) return;
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'alumno': currentAlumno!.toJson(),
      'misionesEnProceso': misionesEnProceso.map((e) => e.toJson()).toList(),
      'misionesCompletadas': misionesCompletadas.map((e) => e.toJson()).toList(),
    };
    await prefs.setString('user_${currentAlumno!.matricula}', jsonEncode(data));
  }

  Future<void> loadUserData(String matricula) async {
    final prefs = await SharedPreferences.getInstance();
    final dataString = prefs.getString('user_$matricula');
    if (dataString != null) {
      try {
        final data = jsonDecode(dataString) as Map<String, dynamic>;
        currentAlumno = Alumno.fromJson(data['alumno'] as Map<String, dynamic>);
        misionesEnProceso.clear();
        misionesEnProceso.addAll(
          (data['misionesEnProceso'] as List<dynamic>)
              .map((e) => MisionEnProceso.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
        misionesCompletadas.clear();
        misionesCompletadas.addAll(
          (data['misionesCompletadas'] as List<dynamic>)
              .map((e) => MisionCompletada.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      } catch (e) {
        misionesEnProceso.clear();
        misionesCompletadas.clear();
      }
    } else {
      misionesEnProceso.clear();
      misionesCompletadas.clear();
    }
    notifyListeners();
  }

  // ── Materias ──────────────────────────────────────────────────────────────
  final List<Materia> materias = [
    Materia(id: 'm1', nombre: 'Ciencias', icono: '🔬', color: 0xFF26A69A),
    Materia(id: 'm2', nombre: 'Historia', icono: '📜', color: 0xFFFF8A65),
    Materia(id: 'm3', nombre: 'Matemáticas', icono: '🔢', color: 0xFFAB47BC),
    Materia(id: 'm4', nombre: 'Geografía', icono: '🌍', color: 0xFF42A5F5),
    Materia(id: 'm5', nombre: 'Español', icono: '📖', color: 0xFFEF5350),
    Materia(id: 'm6', nombre: 'Arte', icono: '🎨', color: 0xFFFFCA28),
    Materia(id: 'm7', nombre: 'Música', icono: '🎵', color: 0xFF66BB6A),
    Materia(id: 'm8', nombre: 'Tecnología', icono: '💻', color: 0xFF78909C),
  ];

  void addMateria(Materia m) {
    materias.add(m);
    notifyListeners();
  }

  // ── Misiones Pendientes ───────────────────────────────────────────────────
  final List<Mision> misionesPendientes = [
    Mision(
      id: 'mp1',
      titulo: 'El Mundo Microscópico',
      descripcion: 'Descubre los secretos que se esconden en una gota de agua.',
      materia: 'Ciencias',
      duracionMin: 5,
      puntos: 50,
      nivel: 'Fácil',
      preguntas: [
        Pregunta(
          enunciado: '¿Qué instrumento se usa para ver células?',
          opciones: ['Telescopio', 'Microscopio', 'Binoculares', 'Lupa'],
          respuestaCorrecta: 1,
        ),
        Pregunta(
          enunciado: '¿Cuál es la unidad básica de la vida?',
          opciones: ['Átomo', 'Molécula', 'Célula', 'Tejido'],
          respuestaCorrecta: 2,
        ),
        Pregunta(
          enunciado: '¿Qué organelo produce energía en la célula?',
          opciones: ['Núcleo', 'Mitocondria', 'Ribosoma', 'Vacuola'],
          respuestaCorrecta: 1,
        ),
      ],
    ),
    Mision(
      id: 'mp2',
      titulo: 'Piratas del Caribe',
      descripcion: 'Aprende sobre la vida en los barcos y los tesoros perdidos.',
      materia: 'Historia',
      duracionMin: 8,
      puntos: 80,
      nivel: 'Normal',
      preguntas: [
        Pregunta(
          enunciado: '¿Quién descubrió América?',
          opciones: ['Marco Polo', 'Cristóbal Colón', 'Vasco da Gama', 'Américo Vespucio'],
          respuestaCorrecta: 1,
        ),
        Pregunta(
          enunciado: '¿En qué año llegó Colón a América?',
          opciones: ['1488', '1500', '1492', '1510'],
          respuestaCorrecta: 2,
        ),
        Pregunta(
          enunciado: '¿Cómo se llamaba el barco principal de Colón?',
          opciones: ['La Pinta', 'La Niña', 'Santa María', 'San Juan'],
          respuestaCorrecta: 2,
        ),
      ],
    ),
    Mision(
      id: 'mp3',
      titulo: 'Desafío Espacial',
      descripcion: 'Suma y resta estrellas para llevar tu cohete a Marte.',
      materia: 'Matemáticas',
      duracionMin: 10,
      puntos: 120,
      nivel: 'Difícil',
      preguntas: [
        Pregunta(
          enunciado: '¿Cuánto es 7 × 8?',
          opciones: ['54', '56', '63', '48'],
          respuestaCorrecta: 1,
        ),
        Pregunta(
          enunciado: '¿Qué planeta está más cerca del Sol?',
          opciones: ['Venus', 'Tierra', 'Mercurio', 'Marte'],
          respuestaCorrecta: 2,
        ),
        Pregunta(
          enunciado: '¿Cuánto es 144 ÷ 12?',
          opciones: ['10', '14', '12', '11'],
          respuestaCorrecta: 2,
        ),
      ],
    ),
    Mision(
      id: 'mp4',
      titulo: 'Capitales del Mundo',
      descripcion: 'Pon a prueba tu conocimiento sobre las capitales.',
      materia: 'Geografía',
      duracionMin: 6,
      puntos: 60,
      nivel: 'Normal',
      preguntas: [
        Pregunta(
          enunciado: '¿Cuál es la capital de Francia?',
          opciones: ['Londres', 'Madrid', 'París', 'Roma'],
          respuestaCorrecta: 2,
        ),
        Pregunta(
          enunciado: '¿Cuál es la capital de Japón?',
          opciones: ['Pekín', 'Tokio', 'Seúl', 'Bangkok'],
          respuestaCorrecta: 1,
        ),
      ],
    ),
  ];

  // ── Misiones En Proceso ───────────────────────────────────────────────────
  final List<MisionEnProceso> misionesEnProceso = [];

  void addMisionEnProceso(Mision m) {
    misionesPendientes.removeWhere((e) => e.id == m.id);
    misionesEnProceso.add(MisionEnProceso(
      mision: m,
      progreso: 0.0,
      minutosRestantes: m.duracionMin,
    ));
    saveUserData();
    notifyListeners();
  }

  // ── Misiones Completadas ──────────────────────────────────────────────────
  final List<MisionCompletada> misionesCompletadas = [];

  void completarMision(MisionEnProceso mep, int calificacion, {List<int> respuestas = const []}) {
    misionesEnProceso.remove(mep);
    misionesCompletadas.add(MisionCompletada(
      mision: mep.mision,
      calificacion: calificacion,
      respuestas: respuestas,
    ));
    saveUserData();
    notifyListeners();
  }
  
  void forzarUpdate() {
    saveUserData();
    notifyListeners();
  }
  
  void buyItem(String emoji, int price, bool isRopa, String name) {
    if (currentAlumno != null && currentAlumno!.puntos >= price) {
      currentAlumno!.puntos -= price;
      currentAlumno!.itemsComprados.add(name);
      if (isRopa) {
        currentAlumno!.ropaActiva = emoji;
      } else {
        currentAlumno!.fondoActivo = emoji;
      }
      saveUserData();
      notifyListeners();
    }
  }
  
  void equipItem(String emoji, bool isRopa) {
    if (currentAlumno != null) {
      if (isRopa) {
        currentAlumno!.ropaActiva = emoji;
      } else {
        currentAlumno!.fondoActivo = emoji;
      }
      saveUserData();
      notifyListeners();
    }
  }
  
  void resetLook() {
    if (currentAlumno != null) {
      currentAlumno!.ropaActiva = null;
      currentAlumno!.fondoActivo = null;
      saveUserData();
      notifyListeners();
    }
  }

  // ── Estadísticas Globales ─────────────────────────────────────────────────
  int get totalPuntos =>
      misionesCompletadas.fold(0, (s, m) => s + m.mision.puntos);

  // ── Ranking ───────────────────────────────────────────────────────────────
  final List<RankingEntry> ranking = [
    RankingEntry(nombre: 'Sofía M.', puntos: 3450, avatar: '🦁', materia: 'Ciencias'),
    RankingEntry(nombre: 'Carlos R.', puntos: 3120, avatar: '🐯', materia: 'Historia'),
    RankingEntry(nombre: 'Valeria G.', puntos: 2980, avatar: '🦊', materia: 'Matemáticas'),
    RankingEntry(nombre: 'Miguel A.', puntos: 2750, avatar: '🐺', materia: 'Geografía'),
    RankingEntry(nombre: 'Daniela L.', puntos: 2500, avatar: '🦋', materia: 'Español'),
    RankingEntry(nombre: 'Andrés P.', puntos: 2300, avatar: '🦅', materia: 'Ciencias'),
    RankingEntry(nombre: 'Isabella F.', puntos: 2100, avatar: '🌟', materia: 'Historia'),
    RankingEntry(nombre: 'Emilio H.', puntos: 1950, avatar: '🚀', materia: 'Matemáticas'),
  ];

  void publishReto(Mision mision) {
    misionesPendientes.add(mision);
    notifyListeners();
  }

  void publishCompletion(Mision mision, int calificacion, {List<int> respuestas = const []}) {
    misionesPendientes.removeWhere((m) => m.id == mision.id);
    misionesCompletadas.add(MisionCompletada(
      mision: mision,
      calificacion: calificacion,
      respuestas: respuestas,
    ));
    notifyListeners();
  }
}
