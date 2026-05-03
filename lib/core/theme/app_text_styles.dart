// lib/core/theme/app_text_styles.dart
// DragonFist — Text style definitions.
// Rajdhani for headings/display, Inter for body/labels.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppTextStyles {
  // ── Display / Heading (Rajdhani) ──────────────────────────────────────────
  static TextStyle displayLarge({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.rajdhani(
        fontSize: fontSize ?? 32,
        fontWeight: fontWeight ?? FontWeight.w700,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle displayMedium({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.rajdhani(
        fontSize: fontSize ?? 26,
        fontWeight: fontWeight ?? FontWeight.w700,
        letterSpacing: 0.3,
        color: color,
      );

  static TextStyle headlineLarge({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.rajdhani(
        fontSize: fontSize ?? 22,
        fontWeight: fontWeight ?? FontWeight.w600,
        letterSpacing: 0.2,
        color: color,
      );

  static TextStyle headlineMedium({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.rajdhani(
        fontSize: fontSize ?? 18,
        fontWeight: fontWeight ?? FontWeight.w600,
        color: color,
      );

  static TextStyle titleLarge({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.rajdhani(
        fontSize: fontSize ?? 16,
        fontWeight: fontWeight ?? FontWeight.w700,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle titleMedium({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.rajdhani(
        fontSize: fontSize ?? 15,
        fontWeight: fontWeight ?? FontWeight.w600,
        letterSpacing: 0.3,
        color: color,
      );

  static TextStyle titleSmall({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.rajdhani(
        fontSize: fontSize ?? 14,
        fontWeight: fontWeight ?? FontWeight.w600,
        letterSpacing: 0.2,
        color: color,
      );

  // ── Body (Inter) ─────────────────────────────────────────────────────────
  static TextStyle bodyLarge({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.inter(
        fontSize: fontSize ?? 16,
        fontWeight: fontWeight ?? FontWeight.w400,
        color: color,
      );

  static TextStyle bodyMedium({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.inter(
        fontSize: fontSize ?? 14,
        fontWeight: fontWeight ?? FontWeight.w400,
        color: color,
      );

  static TextStyle bodySmall({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.inter(
        fontSize: fontSize ?? 12,
        fontWeight: fontWeight ?? FontWeight.w400,
        color: color,
      );

  static TextStyle labelLarge({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.inter(
        fontSize: fontSize ?? 14,
        fontWeight: fontWeight ?? FontWeight.w600,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelMedium({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.inter(
        fontSize: fontSize ?? 12,
        fontWeight: fontWeight ?? FontWeight.w500,
        color: color,
      );

  static TextStyle labelSmall({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.inter(
        fontSize: fontSize ?? 10,
        fontWeight: fontWeight ?? FontWeight.w500,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle caption({Color? color, FontWeight? fontWeight, double? fontSize}) =>
      GoogleFonts.inter(
        fontSize: fontSize ?? 11,
        fontWeight: fontWeight ?? FontWeight.w400,
        color: color,
      );
}
