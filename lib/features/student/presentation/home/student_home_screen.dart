// lib/features/student/presentation/home/student_home_screen.dart
// DragonFist — Student dashboard home tab.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/belt_rank_badge.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../providers/student_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/fees_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/activities_provider.dart';
import 'widgets/summary_card.dart';
import 'widgets/upcoming_class_tile.dart';
import 'widgets/activity_card.dart';
import 'widgets/fee_reminder_banner.dart';

class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(currentStudentProvider);
    final attendanceStats = ref.watch(attendanceStatsProvider);
    final classesAsync = ref.watch(upcomingClassesProvider);
    final activitiesAsync = ref.watch(activitiesProvider);
    final currentFee = ref.watch(currentMonthFeeProvider);
    final hasOverdue = ref.watch(hasOverdueFeeProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── App bar ──────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.darkCrimson, AppColors.dragonRed],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
                child: studentAsync.when(
                  data: (student) => Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Welcome back,',
                              style: AppTextStyles.bodySmall(
                                  color: Colors.white60),
                            ),
                            Text(
                              student?.name ?? 'Student',
                              style: AppTextStyles.headlineLarge(
                                  color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      if (student != null)
                        BeltRankBadge(rank: student.beltRank),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
              collapseMode: CollapseMode.pin,
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Fee reminder banner ────────────────────────────────────
                if (hasOverdue && currentFee != null)
                  FeeReminderBanner(
                    amount: currentFee.amount,
                    onPayNow: () {/* Switch to fees tab */},
                  ).animate().fadeIn().slideY(begin: -0.1),

                if (hasOverdue) const SizedBox(height: 16),

                // ── Summary cards row ──────────────────────────────────────
                Text('At a glance', style: AppTextStyles.titleLarge())
                    .animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 12),
                SizedBox(
                  height: 100,
                  child: classesAsync.when(
                    data: (classes) => ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        // Today's class card
                        SummaryCard(
                          title: 'Next Class',
                          value: classes.isNotEmpty
                              ? classes.first.displayTime
                              : 'No class today',
                          icon: Icons.sports_martial_arts,
                          color: AppColors.dragonRed,
                        ),
                        const SizedBox(width: 12),
                        // Attendance %
                        SummaryCard(
                          title: 'Attendance',
                          value:
                              '${attendanceStats['percentage'] ?? 0}%',
                          icon: Icons.bar_chart_rounded,
                          color: AppColors.successGreen,
                          subtitle:
                              '${attendanceStats['present']}/${attendanceStats['total']} classes',
                        ),
                        const SizedBox(width: 12),
                        // Fees
                        SummaryCard(
                          title: 'Pending Fee',
                          value: currentFee != null && !currentFee.isPaid
                              ? CurrencyFormatter.format(currentFee.amount)
                              : 'All clear',
                          icon: Icons.account_balance_wallet_outlined,
                          color: hasOverdue
                              ? AppColors.errorRed
                              : AppColors.beltGold,
                          badge: hasOverdue ? 'OVERDUE' : null,
                        ),
                      ],
                    ),
                    loading: () => _shimmerRow(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ).animate(delay: 150.ms).fadeIn(),

                const SizedBox(height: 24),

                // ── Upcoming classes ───────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Upcoming Classes',
                        style: AppTextStyles.titleLarge()),
                  ],
                ).animate(delay: 200.ms).fadeIn(),
                const SizedBox(height: 12),
                classesAsync.when(
                  data: (classes) => classes.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'No upcoming classes scheduled.',
                            style: AppTextStyles.bodySmall(
                                color: AppColors.darkTextSecondary),
                          ),
                        )
                      : Column(
                          children: classes
                              .asMap()
                              .entries
                              .map((e) => UpcomingClassTile(
                                    classModel: e.value,
                                  ).animate(delay: (200 + e.key * 60).ms)
                                      .fadeIn()
                                      .slideX(begin: 0.1))
                              .toList(),
                        ),
                  loading: () => _shimmerList(3),
                  error: (e, _) => Text(e.toString()),
                ),

                const SizedBox(height: 24),

                // ── Extra activities ───────────────────────────────────────
                Text('Extra Activities',
                        style: AppTextStyles.titleLarge())
                    .animate(delay: 300.ms).fadeIn(),
                const SizedBox(height: 12),
                activitiesAsync.when(
                  data: (activities) => activities.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'No upcoming activities.',
                            style: AppTextStyles.bodySmall(
                                color: AppColors.darkTextSecondary),
                          ),
                        )
                      : SizedBox(
                          height: 130,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: activities.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, i) => ActivityCard(
                              activity: activities[i],
                            ).animate(delay: (300 + i * 60).ms).fadeIn(),
                          ),
                        ),
                  loading: () => _shimmerRow(height: 130),
                  error: (e, _) => Text(e.toString()),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerRow({double height = 100}) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => Container(
            width: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _shimmerList(int count) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Column(
        children: List.generate(
          count,
          (_) => Container(
            height: 64,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
