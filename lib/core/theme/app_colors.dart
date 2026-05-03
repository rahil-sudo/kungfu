// lib/core/theme/app_colors.dart
// DragonFist — Color token definitions.
// All palette values are defined here as compile-time constants.

import 'package:flutter/material.dart';

abstract final class AppColors {
  // ── Brand ────────────────────────────────────────────────────────────────
  static const Color dragonRed = Color(0xFFC0392B);
  static const Color darkCrimson = Color(0xFF8B0000);
  static const Color beltGold = Color(0xFFB8860B);

  // ── Background ───────────────────────────────────────────────────────────
  static const Color darkBg = Color(0xFF0D0D0D);
  static const Color darkSurface = Color(0xFF1A1A1A);
  static const Color darkCard = Color(0xFF222222);
  static const Color lightBg = Color(0xFFF5F5F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFF0F0F0);
  static const Color darkTextSecondary = Color(0xFF9E9E9E);
  static const Color lightTextPrimary = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF757575);

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color successGreen = Color(0xFF2ECC71);
  static const Color warningAmber = Color(0xFFE67E22);
  static const Color errorRed = Color(0xFFE74C3C);
  static const Color infoBlue = Color(0xFF3498DB);

  // ── Belt Colors ──────────────────────────────────────────────────────────
  static const Color beltWhite = Color(0xFFF5F5F5);
  static const Color beltYellow = Color(0xFFFFD700);
  static const Color beltOrange = Color(0xFFFF8C00);
  static const Color beltGreen = Color(0xFF27AE60);
  static const Color beltBlue = Color(0xFF2980B9);
  static const Color beltBrown = Color(0xFF8B4513);
  static const Color beltBlack = Color(0xFF1A1A1A);

  // ── Utility ──────────────────────────────────────────────────────────────
  static const Color divider = Color(0xFF2A2A2A);
  static const Color border = Color(0xFF2E2E2E);
  static const Color shimmerBase = Color(0xFF1E1E1E);
  static const Color shimmerHighlight = Color(0xFF2C2C2C);

  /// Returns the correct belt color for a given rank string.
  static Color forBeltRank(String rank) => switch (rank.toLowerCase()) {
        'yellow' => beltYellow,
        'orange' => beltOrange,
        'green' => beltGreen,
        'blue' => beltBlue,
        'brown' => beltBrown,
        'black' => beltBlack,
        _ => beltWhite,
      };
}
