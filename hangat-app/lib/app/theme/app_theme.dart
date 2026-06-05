import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HangatColors.primary,
      primary: HangatColors.primary,
      onPrimary: Colors.white,
      secondary: HangatColors.accent,
      surface: HangatColors.surface,
      error: HangatColors.danger,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: HangatColors.background,
    textTheme: GoogleFonts.workSansTextTheme().copyWith(
      displayLarge:  GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w700, color: HangatColors.text),
      displayMedium: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, color: HangatColors.text),
      displaySmall:  GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w600, color: HangatColors.text),
      headlineMedium:GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: HangatColors.text),
      headlineSmall: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: HangatColors.text),
      titleLarge:    GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: HangatColors.text),
      bodyLarge:     GoogleFonts.workSans(fontSize: 16, fontWeight: FontWeight.w400, color: HangatColors.text),
      bodyMedium:    GoogleFonts.workSans(fontSize: 14, fontWeight: FontWeight.w400, color: HangatColors.text),
      labelLarge:    GoogleFonts.workSans(fontSize: 14, fontWeight: FontWeight.w500, color: HangatColors.text),
      bodySmall:     GoogleFonts.workSans(fontSize: 12, fontWeight: FontWeight.w400, color: HangatColors.textMuted),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: HangatColors.surface,
      foregroundColor: HangatColors.text,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: HangatColors.border,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: HangatColors.text),
      iconTheme: const IconThemeData(color: HangatColors.text),
    ),
    cardTheme: CardThemeData(
      color: HangatColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: HangatColors.border, width: 0),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: HangatColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.workSans(fontSize: 16, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: HangatColors.primary,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: const BorderSide(color: HangatColors.border),
        textStyle: GoogleFonts.workSans(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: HangatColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HangatColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HangatColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HangatColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HangatColors.danger),
      ),
      hintStyle: GoogleFonts.workSans(color: HangatColors.textMuted, fontSize: 14),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: HangatColors.surface,
      selectedItemColor: HangatColors.primary,
      unselectedItemColor: HangatColors.textMuted,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    dividerTheme: const DividerThemeData(color: HangatColors.border, thickness: 1, space: 1),
    chipTheme: ChipThemeData(
      backgroundColor: HangatColors.surface,
      selectedColor: HangatColors.primary,
      labelStyle: GoogleFonts.workSans(fontSize: 14, fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: const BorderSide(color: HangatColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
  );
}
