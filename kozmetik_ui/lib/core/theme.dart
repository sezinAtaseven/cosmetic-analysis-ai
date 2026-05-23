import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Coquette Renk Paleti ──────────────────────────────────────────────
  static const Color primaryPink = Color(0xFFF8BBD0); // Yumuşak Pembe
  static const Color primaryTeal = Color(0xFFF8BBD0); // Eski kodların çökmemesi için eklendi
  static const Color secondaryPurple = Color(0xFFF3E5F5); // Lavanta Moru
  static const Color accentGreen = Color(0xFFE8F5E9); // Adaçayı Yeşili
  static const Color textDarkBrown = Color(0xFF4E342E); // Kahverengi Metin
  static const Color backgroundCream = Color(0xFFFFF9F5); // Kremsi Arka Plan
  // ─── Eski Kodları Kurtaracak Köprü Renkler ──────────────────────
  static const Color accentAmber = Color(0xFFFFF9C4); // Pastel Sarı
  static const Color accentCoral = Color(0xFFFFCDD2); // Pastel Somon
  static const Color primaryTealLight = Color(0xFFFCE4EC); // Çok Açık Pembe
  static const Color darkBg = backgroundCream; // Koyu arkaplanı kreme yönlendirdik
  static const Color darkSurface = Colors.white; // Yüzeyleri beyaza yönlendirdik
  static const Color darkCard = Colors.white; // Kartları beyaza yönlendirdik

  // ─── Puanlama Renkleri (Burayı senin eski kodundan aldım) ─────────────
  static const Color scoreGood = Color(0xFFE8F5E9); // Temiz: Adaçayı Yeşili
  static const Color scoreOk = Color(0xFFFFF9C4);   // Orta: Pastel Sarı
  static const Color scoreBad = Color(0xFFFFCDD2);  // Zararlı: Pastel Kırmızı

  // ─── Puan Rengi Fonksiyonu (Eksik olan ve uygulamayı çökerten kısım) ──
  static Color getScoreColor(double score) {
    if (score >= 3.5) return scoreGood;
    if (score >= 2.0) return scoreOk;
    return scoreBad;
  }

  // ─── Coquette Tema ──────────────────────────────────────────────────
  static ThemeData get coquetteTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundCream,
      colorScheme: const ColorScheme.light(
        primary: primaryPink,
        secondary: secondaryPurple,
        surface: Colors.white,
        onPrimary: textDarkBrown,
        onSecondary: textDarkBrown,
        onSurface: textDarkBrown,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.parisienne(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF880E4F), // Koyu Pembe
        ),
        iconTheme: const IconThemeData(color: Color(0xFF880E4F)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: primaryPink, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: secondaryPurple,
          foregroundColor: const Color(0xFF880E4F),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30), // Coquette yuvarlak buton
          ),
          textStyle: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: primaryPink, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: primaryPink, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Color(0xFFAD1457), width: 2),
        ),
        labelStyle: GoogleFonts.montserrat(color: primaryPink),
        prefixIconColor: const Color(0xFFF06292),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: primaryPink.withValues(alpha: 0.3),
        labelStyle: GoogleFonts.montserrat(color: textDarkBrown),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: primaryPink),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: Color(0xFF880E4F),
        unselectedItemColor: primaryPink,
      ),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700, fontSize: 28, color: const Color(0xFF880E4F)),
        headlineMedium: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w600, fontSize: 22, color: const Color(0xFF880E4F)),
        titleLarge: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 18, color: textDarkBrown),
        titleMedium: GoogleFonts.montserrat(fontWeight: FontWeight.w500, fontSize: 16, color: textDarkBrown),
        bodyLarge: GoogleFonts.montserrat(fontSize: 16, color: textDarkBrown),
        bodyMedium: GoogleFonts.montserrat(fontSize: 14, color: textDarkBrown),
        bodySmall: GoogleFonts.montserrat(fontSize: 12, color: textDarkBrown.withValues(alpha: 0.6)),
      ),
    );
  }

  // ─── Glassmorphism Dekorasyon (Eski kodunun Coquette hali) ───────────
  static BoxDecoration get glassDecoration => BoxDecoration(
    color: Colors.white.withValues(alpha: 0.5),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: primaryPink.withValues(alpha: 0.5), width: 1.5),
  );

  static BoxDecoration get gradientBackground => const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFF9F5), Color(0xFFFCE4EC)], // Kremden pudra pembesine
    ),
  );
}