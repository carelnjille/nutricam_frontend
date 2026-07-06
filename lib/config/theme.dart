// ============================================================
//  Theme de l'application (couleurs, styles)
//  Identite visuelle : ROSE de Santa Lucia (Cameroun)
// ============================================================
import 'package:flutter/material.dart';

class AppTheme {
  // Couleur principale : rose Santa Lucia
  static const Color primary = Color(0xFFE23E7A);
  static const Color primaryDark = Color(0xFFB01E5A);
  static const Color accent = Color(0xFFF48FB1);

  // Variantes utilisees selon les usages (pour diversifier joliment)
  static const Color secondary = Color(0xFF8E44AD); // mauve doux
  static const Color info = Color(0xFF0EA5E9); // bleu
  static const Color amber = Color(0xFFF59E0B);

  static const Color good = Color(0xFF16A34A); // vert : a consommer
  static const Color bad = Color(0xFFDC2626); // rouge : a ne pas consommer

  // Couleur standard des barres de nutriments (repli)
  static const Color barColor = Color(0xFFE23E7A);
  static const Color barBackground = Color(0xFFFCE4EC);

  // --- Couleurs d'etat d'avancement (cadre du profil) ---
  static const Color stateLate = Color(0xFFEF4444); // tres en retard : rouge
  static const Color stateBehind = Color(0xFFF59E0B); // en retard : jaune/orange
  static const Color stateOnTrack = Color(0xFF22C55E); // a jour : vert
  static const Color stateAhead = Color(0xFFE9B949); // en avance : doré clair

  // Renvoie la couleur d'un etat (cle backend : late/behind/ontrack/ahead)
  static Color stateColor(String? key) {
    switch (key) {
      case 'late':
        return stateLate;
      case 'behind':
        return stateBehind;
      case 'ahead':
        return stateAhead;
      case 'ontrack':
      default:
        return stateOnTrack;
    }
  }

  // Degrade doux et immersif pour un etat d'avancement.
  static LinearGradient stateGradient(String? key) {
    final base = stateColor(key);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(base, Colors.white, 0.15)!,
        base,
        Color.lerp(base, Colors.black, 0.22)!,
      ],
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Color(0xFF1E293B),
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }
}
