// lib/core/widgets/belt_rank_badge.dart
// DragonFist — Displays a colored belt rank badge chip.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class BeltRankBadge extends StatelessWidget {
  const BeltRankBadge({super.key, required this.rank, this.small = false});

  final String rank;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forBeltRank(rank);
    final label = '${rank[0].toUpperCase()}${rank.substring(1)} Belt';
    final textColor =
        rank.toLowerCase() == 'white' ? Colors.black87 : Colors.white;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        small ? rank.toUpperCase() : label,
        style: GoogleFonts.rajdhani(
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
