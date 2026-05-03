// lib/core/theme/app_theme.dart
// DragonFist — ThemeData definitions for light and dark modes.
// Uses Material 3 ColorScheme seeded from Dragon Red.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static const _seed = AppColors.dragonRed;

  // ── Dark Theme ────────────────────────────────────────────────────────────
  static ThemeData get dark {
    final cs = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
      primary: AppColors.dragonRed,
      secondary: AppColors.beltGold,
      surface: AppColors.darkSurface,
      error: AppColors.errorRed,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.darkBg,
      cardColor: AppColors.darkCard,
      dividerColor: AppColors.divider,
      textTheme: _textTheme(Brightness.dark),
      appBarTheme: _appBarTheme(cs, Brightness.dark),
      bottomNavigationBarTheme: _bottomNavTheme(cs),
      navigationBarTheme: _navigationBarTheme(cs, Brightness.dark),
      cardTheme: _cardTheme(Brightness.dark),
      inputDecorationTheme: _inputTheme(cs, Brightness.dark),
      elevatedButtonTheme: _elevatedBtnTheme(cs),
      textButtonTheme: _textBtnTheme(cs),
      chipTheme: _chipTheme(cs, Brightness.dark),
      snackBarTheme: _snackBarTheme(cs, Brightness.dark),
      dialogTheme: _dialogTheme(Brightness.dark),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.dragonRed,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
    );
  }

  // ── Light Theme ───────────────────────────────────────────────────────────
  static ThemeData get light {
    final cs = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
      primary: AppColors.dragonRed,
      secondary: AppColors.beltGold,
      surface: AppColors.lightSurface,
      error: AppColors.errorRed,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.lightBg,
      cardColor: AppColors.lightCard,
      dividerColor: Colors.black12,
      textTheme: _textTheme(Brightness.light),
      appBarTheme: _appBarTheme(cs, Brightness.light),
      bottomNavigationBarTheme: _bottomNavTheme(cs),
      navigationBarTheme: _navigationBarTheme(cs, Brightness.light),
      cardTheme: _cardTheme(Brightness.light),
      inputDecorationTheme: _inputTheme(cs, Brightness.light),
      elevatedButtonTheme: _elevatedBtnTheme(cs),
      textButtonTheme: _textBtnTheme(cs),
      chipTheme: _chipTheme(cs, Brightness.light),
      snackBarTheme: _snackBarTheme(cs, Brightness.light),
      dialogTheme: _dialogTheme(Brightness.light),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.dragonRed,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
    );
  }

  // ── Sub-theme helpers ─────────────────────────────────────────────────────
  static TextTheme _textTheme(Brightness brightness) {
    final base = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    return GoogleFonts.interTextTheme(base);
  }

  static AppBarTheme _appBarTheme(ColorScheme cs, Brightness brightness) =>
      AppBarTheme(
        backgroundColor: brightness == Brightness.dark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        foregroundColor: cs.primary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: GoogleFonts.rajdhani(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: brightness == Brightness.dark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
        ),
        iconTheme: IconThemeData(color: cs.primary),
      );

  static BottomNavigationBarThemeData _bottomNavTheme(ColorScheme cs) =>
      BottomNavigationBarThemeData(
        selectedItemColor: cs.primary,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.transparent,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      );

  static NavigationBarThemeData _navigationBarTheme(
          ColorScheme cs, Brightness brightness) =>
      NavigationBarThemeData(
        backgroundColor: brightness == Brightness.dark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        indicatorColor: cs.primary.withValues(alpha: 0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: cs.primary, size: 24);
          }
          return const IconThemeData(color: Colors.grey, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: cs.primary,
            );
          }
          return GoogleFonts.inter(fontSize: 11, color: Colors.grey);
        }),
      );

  static CardThemeData _cardTheme(Brightness brightness) => CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.07)
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        margin: EdgeInsets.zero,
      );

  static InputDecorationTheme _inputTheme(
          ColorScheme cs, Brightness brightness) =>
      InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.dark
            ? AppColors.darkCard
            : Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.error, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: GoogleFonts.inter(fontSize: 14),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: brightness == Brightness.dark
              ? AppColors.darkTextSecondary
              : AppColors.lightTextSecondary,
        ),
      );

  static ElevatedButtonThemeData _elevatedBtnTheme(ColorScheme cs) =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.dragonRed,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      );

  static TextButtonThemeData _textBtnTheme(ColorScheme cs) =>
      TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  static ChipThemeData _chipTheme(ColorScheme cs, Brightness brightness) =>
      ChipThemeData(
        backgroundColor: brightness == Brightness.dark
            ? AppColors.darkCard
            : Colors.grey.shade200,
        selectedColor: cs.primary.withValues(alpha: 0.2),
        labelStyle: GoogleFonts.inter(fontSize: 13),
        side: BorderSide(
          color: brightness == Brightness.dark
              ? Colors.white12
              : Colors.black12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      );

  static SnackBarThemeData _snackBarTheme(
          ColorScheme cs, Brightness brightness) =>
      SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: brightness == Brightness.dark
            ? AppColors.darkCard
            : AppColors.darkSurface,
        contentTextStyle: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.white,
        ),
      );

  static DialogThemeData _dialogTheme(Brightness brightness) => DialogThemeData(
        backgroundColor: brightness == Brightness.dark
            ? AppColors.darkCard
            : AppColors.lightSurface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 8,
        titleTextStyle: GoogleFonts.rajdhani(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: brightness == Brightness.dark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
        ),
      );
}
