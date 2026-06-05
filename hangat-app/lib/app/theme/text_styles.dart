import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class HangatTextStyles {
  HangatTextStyles._();

  // Outfit — heading
  static TextStyle displayLg = GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w700, color: HangatColors.text, height: 1.25);
  static TextStyle h1        = GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, color: HangatColors.text, height: 1.29);
  static TextStyle h2        = GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w600, color: HangatColors.text, height: 1.33);
  static TextStyle h3        = GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: HangatColors.text, height: 1.4);
  static TextStyle titleMd   = GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: HangatColors.text, height: 1.44);

  // Work Sans — body
  static TextStyle bodyLg  = GoogleFonts.workSans(fontSize: 16, fontWeight: FontWeight.w400, color: HangatColors.text, height: 1.5);
  static TextStyle bodyMd  = GoogleFonts.workSans(fontSize: 14, fontWeight: FontWeight.w400, color: HangatColors.text, height: 1.43);
  static TextStyle label   = GoogleFonts.workSans(fontSize: 14, fontWeight: FontWeight.w500, color: HangatColors.text, height: 1.43);
  static TextStyle caption = GoogleFonts.workSans(fontSize: 12, fontWeight: FontWeight.w400, color: HangatColors.textMuted, height: 1.33);

  // Convenience — muted variants
  static TextStyle bodyLgMuted  = bodyLg.copyWith(color: HangatColors.textMuted);
  static TextStyle bodyMdMuted  = bodyMd.copyWith(color: HangatColors.textMuted);
  static TextStyle labelMuted   = label.copyWith(color: HangatColors.textMuted);
}
