import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Warna Utama BIRU ──
  static const Color primary        = Color(0xFF3D5AF1); // biru utama
  static const Color primaryLight   = Color(0xFF6B7FFF); // biru muda
  static const Color primaryDark    = Color(0xFF2541D4); // biru gelap
  static const Color primarySurface = Color(0xFFEEF0FF); // biru sangat muda (background chip)

  static const Color backgroundLight = Color(0xFFF6F7FB);
  static const Color backgroundDark  = Color(0xFF0F1023);

  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark  = Color(0xFF1A1D3A);

  static const Color cardDark = Color(0xFF222546);

  static const Color textPrimaryLight   = Color(0xFF1A1D3A);
  static const Color textPrimaryDark    = Color(0xFFEEEFFF);
  static const Color textSecondaryLight = Color(0xFF8A8FA8);
  static const Color textSecondaryDark  = Color(0xFF6B7099);

  static const Color borderLight = Color(0xFFE8EAF6);
  static const Color borderDark  = Color(0xFF2C3060);

  // ── Warna Status ──
  static const Color statusOpen       = Color(0xFF3D5AF1);
  static const Color statusInProgress = Color(0xFFFF9800);
  static const Color statusResolved   = Color(0xFF4CAF50);
  static const Color statusClosed     = Color(0xFF9E9E9E);

  static const Color priorityHigh   = Color(0xFFF44336);
  static const Color priorityMedium = Color(0xFFFF9800);
  static const Color priorityLow    = Color(0xFF4CAF50);

  static TextTheme _textTheme(Color primary, Color secondary) =>
      GoogleFonts.interTextTheme().copyWith(
        displayLarge:   GoogleFonts.inter(fontWeight: FontWeight.w700, color: primary, fontSize: 32),
        headlineLarge:  GoogleFonts.inter(fontWeight: FontWeight.w700, color: primary, fontSize: 24),
        headlineMedium: GoogleFonts.inter(fontWeight: FontWeight.w600, color: primary, fontSize: 20),
        titleLarge:     GoogleFonts.inter(fontWeight: FontWeight.w600, color: primary, fontSize: 18),
        titleMedium:    GoogleFonts.inter(fontWeight: FontWeight.w500, color: primary, fontSize: 16),
        titleSmall:     GoogleFonts.inter(fontWeight: FontWeight.w500, color: secondary, fontSize: 14),
        bodyLarge:      GoogleFonts.inter(fontWeight: FontWeight.w400, color: primary, fontSize: 16),
        bodyMedium:     GoogleFonts.inter(fontWeight: FontWeight.w400, color: primary, fontSize: 14),
        bodySmall:      GoogleFonts.inter(fontWeight: FontWeight.w400, color: secondary, fontSize: 12),
        labelLarge:     GoogleFonts.inter(fontWeight: FontWeight.w600, color: primary, fontSize: 14),
        labelSmall:     GoogleFonts.inter(fontWeight: FontWeight.w500, color: secondary, fontSize: 11),
      );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: backgroundLight,
    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      surface: surfaceLight,
      onSurface: textPrimaryLight,
    ),
    textTheme: _textTheme(textPrimaryLight, textSecondaryLight),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: backgroundLight,
      foregroundColor: textPrimaryLight,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.inter(
        fontWeight: FontWeight.w700, fontSize: 22, color: textPrimaryLight),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: borderLight),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      labelStyle: GoogleFonts.inter(color: textSecondaryLight, fontSize: 14),
      hintStyle:  GoogleFonts.inter(color: textSecondaryLight, fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(double.infinity, 52),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surfaceLight,
      selectedItemColor: primary,
      unselectedItemColor: textSecondaryLight,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    dividerTheme: const DividerThemeData(color: borderLight, thickness: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: primary),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: backgroundDark,
    colorScheme: const ColorScheme.dark(
      primary: primaryLight,
      onPrimary: Colors.white,
      surface: surfaceDark,
      onSurface: textPrimaryDark,
    ),
    textTheme: _textTheme(textPrimaryDark, textSecondaryDark),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: backgroundDark,
      foregroundColor: textPrimaryDark,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.inter(
        fontWeight: FontWeight.w700, fontSize: 22, color: textPrimaryDark),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: borderDark),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryLight, width: 1.5),
      ),
      labelStyle: GoogleFonts.inter(color: textSecondaryDark, fontSize: 14),
      hintStyle:  GoogleFonts.inter(color: textSecondaryDark, fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryLight,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(double.infinity, 52),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surfaceDark,
      selectedItemColor: primaryLight,
      unselectedItemColor: textSecondaryDark,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    dividerTheme: const DividerThemeData(color: borderDark, thickness: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: primaryLight),
  );

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':        return statusOpen;
      case 'in progress': return statusInProgress;
      case 'resolved':    return statusResolved;
      case 'closed':      return statusClosed;
      default:            return statusClosed;
    }
  }

  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':   return priorityHigh;
      case 'medium': return priorityMedium;
      case 'low':    return priorityLow;
      default:       return statusClosed;
    }
  }
}