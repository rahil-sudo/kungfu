// lib/core/widgets/fee_status_badge.dart
// DragonFist — Colored status badge for fee payment state.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class FeeStatusBadge extends StatelessWidget {
  const FeeStatusBadge({super.key, required this.status, this.small = false});

  final String status; // "paid" | "pending" | "overdue"
  final bool small;

  @override
  Widget build(BuildContext context) {
    final (color, icon, label) = switch (status.toLowerCase()) {
      'paid' => (AppColors.successGreen, Icons.check_circle_outline, 'Paid'),
      'overdue' => (AppColors.errorRed, Icons.warning_amber_outlined, 'Overdue'),
      _ => (AppColors.warningAmber, Icons.access_time, 'Pending'),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: small ? 12 : 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: small ? 10 : 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
