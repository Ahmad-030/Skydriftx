import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Light color palette
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryDark = Color(0xFF1565C0);
  static const Color accent = Color(0xFFFF6B35);
  static const Color accentLight = Color(0xFFFFE0D0);
  static const Color sky = Color(0xFFE3F2FD);
  static const Color skyMid = Color(0xFFBBDEFB);
  static const Color cloud = Color(0xFFF5F9FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF0D1B2A);
  static const Color textMid = Color(0xFF4A6274);
  static const Color textLight = Color(0xFF8BA5B5);
  static const Color success = Color(0xFF4CAF50);
  static const Color gold = Color(0xFFFFB300);
  static const Color danger = Color(0xFFE53935);
  static const Color cardBg = Color(0xFFF0F7FF);
  static const Color border = Color(0xFFD0E8FF);

  static ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        primaryColor: primary,
        scaffoldBackgroundColor: sky,
        colorScheme: const ColorScheme.light(
          primary: primary,
          secondary: accent,
          surface: white,
          error: danger,
        ),
        textTheme: GoogleFonts.poppinsTextTheme().copyWith(
          displayLarge: GoogleFonts.fredoka(
            fontSize: 48,
            fontWeight: FontWeight.w700,
            color: textDark,
          ),
          displayMedium: GoogleFonts.fredoka(
            fontSize: 36,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
          headlineLarge: GoogleFonts.fredoka(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
          headlineMedium: GoogleFonts.fredoka(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
          bodyLarge: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: textDark,
          ),
          bodyMedium: GoogleFonts.poppins(
            fontSize: 14,
            color: textMid,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: white,
            elevation: 4,
            shadowColor: primary.withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
        ),
        cardTheme: CardThemeData(
          color: white,
          elevation: 6,
          shadowColor: primary.withOpacity(0.15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        useMaterial3: true,
      );
}
