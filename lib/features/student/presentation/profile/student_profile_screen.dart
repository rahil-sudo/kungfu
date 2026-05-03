// lib/features/student/presentation/profile/student_profile_screen.dart
// DragonFist — Student profile tab with details and logout.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/belt_rank_badge.dart';
import '../../providers/student_provider.dart';
import '../../../auth/providers/auth_provider.dart';

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(currentStudentProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: studentAsync.when(
        data: (student) {
          if (student == null) {
            return const Center(child: Text('Profile not found.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Avatar + name ──────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          colors: [AppColors.dragonRed, AppColors.darkCrimson],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          student.initials,
                          style: AppTextStyles.displayLarge(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(student.name, style: AppTextStyles.headlineLarge()),
                    const SizedBox(height: 6),
                    BeltRankBadge(rank: student.beltRank),
                    const SizedBox(height: 4),
                    Text(
                      '${student.batch.toUpperCase()} BATCH',
                      style: AppTextStyles.caption(
                          color: AppColors.darkTextSecondary),
                    ),
                  ],
                ).animate().fadeIn().slideY(begin: -0.05),
              ),
              const SizedBox(height: 28),

              // ── Info tiles ─────────────────────────────────────────────
              _InfoCard(
                title: 'Contact Information',
                children: [
                  _InfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: student.email),
                  _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: student.phone),
                ],
              ).animate(delay: 100.ms).fadeIn(),
              const SizedBox(height: 12),
              _InfoCard(
                title: 'Training Details',
                children: [
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Join Date',
                    value: DateFormatter.dayMonthYear(student.joinDate),
                  ),
                  _InfoRow(
                    icon: Icons.schedule,
                    label: 'Batch',
                    value:
                        '${student.batch[0].toUpperCase()}${student.batch.substring(1)}',
                  ),
                  _InfoRow(
                    icon: Icons.military_tech_outlined,
                    label: 'Belt Rank',
                    value:
                        '${student.beltRank[0].toUpperCase()}${student.beltRank.substring(1)} Belt',
                  ),
                ],
              ).animate(delay: 150.ms).fadeIn(),
              const SizedBox(height: 24),

              // ── Logout button ──────────────────────────────────────────
              ElevatedButton.icon(
                onPressed: () => _confirmLogout(context, ref),
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade900,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ).animate(delay: 200.ms).fadeIn(),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) {
                context.goNamed(RouteNames.login);
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorRed,
                foregroundColor: Colors.white),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Text(title, style: AppTextStyles.labelLarge()),
          ),
          const Divider(height: 20),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.dragonRed),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppTextStyles.caption(
                      color: AppColors.darkTextSecondary)),
              Text(value, style: AppTextStyles.bodyMedium()),
            ],
          ),
        ],
      ),
    );
  }
}
