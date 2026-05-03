// lib/features/teacher/presentation/settings/settings_screen.dart
// DragonFist — Teacher settings screen: fee structure, reminders, activities, logout.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/reminders_provider.dart';
import '../teachers/manage_teachers_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _reminderBatch = 'all';
  final _reminderTitleCtrl =
      TextEditingController(text: 'Fee Reminder');
  final _reminderBodyCtrl =
      TextEditingController(text: 'Your monthly fee is due. Please pay promptly.');

  @override
  void dispose() {
    _reminderTitleCtrl.dispose();
    _reminderBodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sendState = ref.watch(remindersNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Fee Reminders section ─────────────────────────────────────
          const _SectionHeader(title: 'Fee Reminders')
              .animate(delay: 50.ms).fadeIn(),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark
                      ? Colors.white10
                      : Colors.black.withValues(alpha: 0.07)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Target Batch', style: AppTextStyles.labelMedium()),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _reminderBatch,
                  decoration: const InputDecoration(),
                  items: ['all', 'morning', 'evening', 'weekend']
                      .map((b) => DropdownMenuItem(
                            value: b,
                            child: Text(
                                b == 'all'
                                    ? 'All Students'
                                    : '${b[0].toUpperCase()}${b.substring(1)}'),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _reminderBatch = v!),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Notification Title',
                  controller: _reminderTitleCtrl,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Notification Body',
                  controller: _reminderBodyCtrl,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                CustomButton(
                  label: 'Send Reminder',
                  icon: Icons.notifications_active_outlined,
                  isLoading: sendState.isLoading,
                  onPressed: () => _sendReminder(context),
                ),
              ],
            ),
          ).animate(delay: 100.ms).fadeIn(),
          const SizedBox(height: 20),

          // ── Manage Teachers section ───────────────────────────────────
          const _SectionHeader(title: 'Admin')
              .animate(delay: 130.ms).fadeIn(),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark
                      ? Colors.white10
                      : Colors.black.withValues(alpha: 0.07)),
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.dragonRed.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.school_outlined,
                    color: AppColors.dragonRed, size: 20),
              ),
              title: Text('Manage Teachers',
                  style: AppTextStyles.bodyMedium()),
              subtitle: Text('Add or remove teacher accounts',
                  style: AppTextStyles.bodySmall(
                      color: AppColors.darkTextSecondary)),
              trailing: const Icon(Icons.chevron_right,
                  color: AppColors.darkTextSecondary),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const ManageTeachersScreen()),
              ),
            ),
          ).animate(delay: 160.ms).fadeIn(),
          const SizedBox(height: 20),

          // ── App Info ─────────────────────────────────────────────────
          const _SectionHeader(title: 'App Info').animate(delay: 150.ms).fadeIn(),

          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isDark
                      ? Colors.white10
                      : Colors.black.withValues(alpha: 0.07)),
            ),
            child: const Column(
              children: [
                _InfoTile(
                    icon: Icons.info_outline,
                    title: 'Version',
                    value: '1.0.0'),
                Divider(height: 1, indent: 52),
                _InfoTile(
                    icon: Icons.code,
                    title: 'Package',
                    value: 'com.dragonfist.kungfu'),
                Divider(height: 1, indent: 52),
                _InfoTile(
                    icon: Icons.cloud_outlined,
                    title: 'Backend',
                    value: 'Supabase'),
              ],
            ),
          ).animate(delay: 200.ms).fadeIn(),
          const SizedBox(height: 24),

          // ── Logout ────────────────────────────────────────────────────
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
          ).animate(delay: 250.ms).fadeIn(),
        ],
      ),
    );
  }

  Future<void> _sendReminder(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final success = await ref
        .read(remindersNotifierProvider.notifier)
        .sendReminder(
          targetBatch: _reminderBatch,
          title: _reminderTitleCtrl.text.trim(),
          body: _reminderBodyCtrl.text.trim(),
        );
    if (mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(success ? 'Reminder sent!' : 'Failed to send.'),
          backgroundColor:
              success ? AppColors.successGreen : AppColors.errorRed,
        ),
      );
    }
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
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) context.goNamed(RouteNames.login);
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: AppTextStyles.titleLarge()),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(
      {required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.dragonRed, size: 20),
      title: Text(title, style: AppTextStyles.bodyMedium()),
      trailing: Text(value,
          style: AppTextStyles.bodySmall(
              color: AppColors.darkTextSecondary)),
    );
  }
}
