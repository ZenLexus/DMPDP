import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Color Palette (mirrors CSS variables) ───────────────────
class AppColors {
  static const navy   = Color(0xFF0F1F3D);
  static const navy2  = Color(0xFF162847);
  static const navy3  = Color(0xFF1E3560);
  static const gold   = Color(0xFFC8901A);
  static const gold2  = Color(0xFFE8A820);
  static const gold3  = Color(0xFFF5C842);
  static const teal   = Color(0xFF0E7490);
  static const green  = Color(0xFF059669);
  static const red    = Color(0xFFDC2626);
  static const amber  = Color(0xFFD97706);
  static const sky    = Color(0xFF0284C7);
  static const slate  = Color(0xFFF1F5F9);
  static const white  = Color(0xFFFFFFFF);
  static const ink    = Color(0xFF0F172A);
  static const muted  = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);

  // Role colors
  static Color roleColor(String role) {
    switch (role) {
      case 'admin':    return red;
      case 'official': return teal;
      case 'resident': return green;
      default:         return navy;
    }
  }
}

// ── Text Styles ─────────────────────────────────────────────
class AppText {
  static TextStyle playfair({double size = 16, FontWeight weight = FontWeight.w700, Color color = AppColors.ink}) =>
      GoogleFonts.playfairDisplay(fontSize: size, fontWeight: weight, color: color);

  static TextStyle dmSans({double size = 14, FontWeight weight = FontWeight.w400, Color color = AppColors.ink, double? letterSpacing}) =>
      GoogleFonts.dmSans(fontSize: size, fontWeight: weight, color: color, letterSpacing: letterSpacing);
}

// ── Theme ────────────────────────────────────────────────────
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy, brightness: Brightness.light),
    scaffoldBackgroundColor: AppColors.slate,
    textTheme: GoogleFonts.dmSansTextTheme(),
    cardTheme: const CardThemeData(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppColors.border, width: 1.5),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13),
      ),
    ),
  );
}

// ── Decoration Helpers ───────────────────────────────────────
BoxDecoration cardDecoration({Color? color, double radius = 12}) => BoxDecoration(
  color: color ?? AppColors.white,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: AppColors.border, width: 1.5),
);

BoxDecoration shadowCard({double radius = 12}) => BoxDecoration(
  color: AppColors.white,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: AppColors.border, width: 1.5),
  boxShadow: const [BoxShadow(color: Color(0x1A0F1F3D), blurRadius: 24, offset: Offset(0, 4))],
);