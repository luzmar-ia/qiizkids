import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Color Palette ────────────────────────────────────────────────────────────
class QKColors {
  static const mint = Color(0xFF4DB6AC);
  static const mintLight = Color(0xFF80CBC4);
  static const mintDark = Color(0xFF00897B);
  static const cream = Color(0xFFF9F7F2);
  static const creamDark = Color(0xFFEDE9DF);
  static const brown = Color(0xFF5D4037);
  static const brownLight = Color(0xFF8D6E63);
  static const brownDark = Color(0xFF3E2723);
  static const white = Color(0xFFFFFFFF);
  static const success = Color(0xFF66BB6A);
  static const warning = Color(0xFFFFB74D);
  static const science = Color(0xFF26A69A);
  static const history = Color(0xFFFF8A65);
  static const math = Color(0xFFAB47BC);
  static const geography = Color(0xFF42A5F5);
  static const spanish = Color(0xFFEF5350);

  // Gradient presets
  static const mintGradient = LinearGradient(
    colors: [Color(0xFF80CBC4), Color(0xFF4DB6AC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const creamGradient = LinearGradient(
    colors: [Color(0xFFF9F7F2), Color(0xFFEDE9DF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

// ─── Border Radius (Claymorphism) ─────────────────────────────────────────────
class QKRadius {
  static const double card = 25.0;
  static const double button = 25.0;
  static const double chip = 20.0;
  static const double input = 18.0;
  static const borderCard = BorderRadius.all(Radius.circular(card));
  static const borderButton = BorderRadius.all(Radius.circular(button));
  static const borderInput = BorderRadius.all(Radius.circular(input));
}

// ─── Shadows (Clay feel) ──────────────────────────────────────────────────────
class QKShadow {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: QKColors.brownLight.withValues(alpha: 0.12),
          blurRadius: 16,
          offset: const Offset(0, 6),
          spreadRadius: 0,
        ),
        BoxShadow(
          color: QKColors.white.withValues(alpha: 0.8),
          blurRadius: 8,
          offset: const Offset(0, -2),
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get button => [
        BoxShadow(
          color: QKColors.mintDark.withValues(alpha: 0.35),
          blurRadius: 10,
          offset: const Offset(0, 5),
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get navBar => [
        BoxShadow(
          color: QKColors.brownLight.withValues(alpha: 0.15),
          blurRadius: 20,
          offset: const Offset(0, -4),
          spreadRadius: 0,
        ),
      ];
}

// ─── App Theme ────────────────────────────────────────────────────────────────
ThemeData qkTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: QKColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: QKColors.mint,
      primary: QKColors.mint,
      secondary: QKColors.brown,
      surface: QKColors.cream,
    ),
    textTheme: GoogleFonts.nunitoTextTheme().copyWith(
      displayLarge: GoogleFonts.nunito(
        fontWeight: FontWeight.w800,
        color: QKColors.brown,
      ),
      headlineMedium: GoogleFonts.nunito(
        fontWeight: FontWeight.w700,
        color: QKColors.brown,
      ),
      titleLarge: GoogleFonts.nunito(
        fontWeight: FontWeight.w700,
        color: QKColors.brown,
      ),
      bodyLarge: GoogleFonts.nunito(color: QKColors.brownLight),
      bodyMedium: GoogleFonts.nunito(color: QKColors.brownLight),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: QKColors.cream,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.nunito(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: QKColors.mint,
      ),
      iconTheme: const IconThemeData(color: QKColors.brown),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: QKColors.white,
      selectedItemColor: QKColors.mint,
      unselectedItemColor: QKColors.brownLight,
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
      unselectedLabelStyle: TextStyle(fontSize: 10),
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: QKColors.creamDark,
      border: OutlineInputBorder(
        borderRadius: QKRadius.borderInput,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: QKRadius.borderInput,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: QKRadius.borderInput,
        borderSide: const BorderSide(color: QKColors.mint, width: 2),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
  );
}
