// lib/features/teacher/presentation/overview/teacher_overview_screen.dart
// DragonFist — Teacher dashboard overview with stats, activity feed, and quick actions.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../providers/teacher_provider.dart';

class TeacherOverviewScreen extends ConsumerWidget {
  const TeacherOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 100,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.darkCrimson, AppColors.dragonRed],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 56, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DragonFist Admin',
                        style: AppTextStyles.headlineLarge(
                            color: Colors.white)),
                    Text('Welcome back, Sensei',
                        style: AppTextStyles.bodySmall(
                            color: Colors.white60)),
                  ],
                ),
              ),
              collapseMode: CollapseMode.pin,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Stats row ────────────────────────────────────────────
                statsAsync.when(
                  data: (stats) => Row(
                    children: [
                      _StatCard(
                        title: 'Students',
                        value: '${stats['totalStudents']}',
                        icon: Icons.people,
                        color: AppColors.infoBlue,
                      ),
                      const SizedBox(width: 10),
                      _StatCard(
                        title: 'Classes/Week',
                        value: '${stats['classesThisWeek']}',
                        icon: Icons.sports_martial_arts,
                        color: AppColors.successGreen,
                      ),
                      const SizedBox(width: 10),
                      _StatCard(
                        title: 'Pending Fees',
                        value: CurrencyFormatter.compact(
                            stats['pendingFees'] as num),
                        icon: Icons.account_balance_wallet,
                        color: AppColors.warningAmber,
                      ),
                    ],
                  ).animate().fadeIn(),
                  loading: () => const SizedBox(height: 80,
                      child: Center(child: CircularProgressIndicator())),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 24),

                // ── Quick actions ────────────────────────────────────────
                Text('Quick Actions', style: AppTextStyles.titleLarge())
                    .animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _QuickActionButton(
                      icon: Icons.fact_check_outlined,
                      label: 'Mark\nAttendance',
                      color: AppColors.dragonRed,
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _QuickActionButton(
                      icon: Icons.person_add_outlined,
                      label: 'Add\nStudent',
                      color: AppColors.infoBlue,
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _QuickActionButton(
                      icon: Icons.calendar_today_outlined,
                      label: 'Schedule\nClass',
                      color: AppColors.beltGold,
                      onTap: () {},
                    ),
                  ],
                ).animate(delay: 150.ms).fadeIn(),
                const SizedBox(height: 24),

                // ── Info box ─────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.dragonRed.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.dragonRed.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: AppColors.dragonRed, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Use the tabs below to manage students, mark attendance, schedule classes, and configure settings.',
                          style: AppTextStyles.bodySmall(),
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 200.ms).fadeIn(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.07)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 8),
            Text(value, style: AppTextStyles.headlineMedium(color: color)),
            Text(title,
                style: AppTextStyles.caption(
                    color: AppColors.darkTextSecondary)),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTextStyles.caption(color: color),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
