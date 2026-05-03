// lib/features/student/presentation/home/widgets/fee_reminder_banner.dart
// DragonFist — Red gradient banner shown when student has an overdue fee.

import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/currency_formatter.dart';

class FeeReminderBanner extends StatelessWidget {
  const FeeReminderBanner({
    super.key,
    required this.amount,
    required this.onPayNow,
  });

  final double amount;
  final VoidCallback onPayNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkCrimson, AppColors.dragonRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fee Overdue!',
                  style: AppTextStyles.labelLarge(color: Colors.white),
                ),
                Text(
                  '${CurrencyFormatter.format(amount)} pending',
                  style: AppTextStyles.bodySmall(color: Colors.white70),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onPayNow,
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.dragonRed,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Pay Now',
                style: AppTextStyles.labelMedium(color: AppColors.dragonRed)),
          ),
        ],
      ),
    );
  }
}
