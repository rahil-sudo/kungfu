// lib/features/student/presentation/fees/student_fees_screen.dart
// DragonFist — Student fees tab: current fee status + payment history.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/fee_status_badge.dart';
import '../../providers/fees_provider.dart';
import '../../models/fee_model.dart';

class StudentFeesScreen extends ConsumerWidget {
  const StudentFeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(studentFeesProvider);
    final currentFee = ref.watch(currentMonthFeeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Fees')),
      body: feesAsync.when(
        data: (fees) => fees.isEmpty
            ? const EmptyStateWidget(
                icon: Icons.account_balance_wallet_outlined,
                title: 'No fee records',
                message: 'Your fee records will appear here.',
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Current month card ─────────────────────────────────
                  if (currentFee != null) _CurrentFeeCard(fee: currentFee)
                    .animate().fadeIn().slideY(begin: -0.05),
                  const SizedBox(height: 20),
                  Text('Payment History', style: AppTextStyles.titleLarge())
                    .animate(delay: 100.ms).fadeIn(),
                  const SizedBox(height: 12),
                  ...fees.asMap().entries.map(
                        (e) => _PaymentHistoryTile(fee: e.value)
                            .animate(delay: (100 + e.key * 50).ms)
                            .fadeIn()
                            .slideX(begin: 0.05),
                      ),
                ],
              ),
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorStateWidget(message: e.toString()),
      ),
    );
  }
}

class _CurrentFeeCard extends StatelessWidget {
  const _CurrentFeeCard({required this.fee});
  final FeeModel fee;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: fee.isOverdue
            ? const LinearGradient(
                colors: [AppColors.darkCrimson, AppColors.dragonRed])
            : fee.isPaid
                ? const LinearGradient(
                    colors: [Color(0xFF1B5E20), AppColors.successGreen])
                : null,
        color: fee.isPending && !fee.isOverdue
            ? isDark
                ? AppColors.darkCard
                : Colors.white
            : null,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: fee.isPending && !fee.isOverdue
              ? isDark
                  ? Colors.white10
                  : Colors.black12
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Month Fee',
                style: AppTextStyles.labelMedium(
                    color: fee.isPending && !fee.isOverdue
                        ? null
                        : Colors.white70),
              ),
              FeeStatusBadge(status: fee.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            CurrencyFormatter.format(fee.amount),
            style: AppTextStyles.displayMedium(
                color: fee.isPending && !fee.isOverdue ? null : Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Due: ${DateFormatter.dayMonthYear(fee.dueDate)}',
            style: AppTextStyles.bodySmall(
                color: fee.isPending && !fee.isOverdue
                    ? AppColors.darkTextSecondary
                    : Colors.white70),
          ),
          if (!fee.isPaid) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.message_outlined, size: 16),
              label: const Text('Contact Admin'),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    fee.isOverdue ? Colors.white : AppColors.dragonRed,
                foregroundColor:
                    fee.isOverdue ? AppColors.dragonRed : Colors.white,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentHistoryTile extends StatelessWidget {
  const _PaymentHistoryTile({required this.fee});
  final FeeModel fee;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.beltGold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.receipt_long_outlined,
                color: AppColors.beltGold, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fee.month,
                    style: AppTextStyles.labelLarge()),
                if (fee.paidDate != null)
                  Text(
                    'Paid on ${DateFormatter.dayMonthYear(fee.paidDate!)}',
                    style: AppTextStyles.caption(
                        color: AppColors.darkTextSecondary),
                  ),
                if (fee.method != null)
                  Text(
                    fee.method!.toUpperCase(),
                    style: AppTextStyles.caption(
                        color: AppColors.darkTextSecondary),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(CurrencyFormatter.format(fee.amount),
                  style: AppTextStyles.labelLarge()),
              const SizedBox(height: 4),
              FeeStatusBadge(status: fee.status, small: true),
            ],
          ),
        ],
      ),
    );
  }
}
