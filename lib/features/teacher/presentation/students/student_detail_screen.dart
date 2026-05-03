// lib/features/teacher/presentation/students/student_detail_screen.dart
// DragonFist — Full student detail view with edit and delete actions.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/belt_rank_badge.dart';
import '../../providers/all_students_provider.dart';
import '../../providers/teacher_provider.dart';
import '../../../student/models/student_model.dart';

class StudentDetailScreen extends ConsumerWidget {
  const StudentDetailScreen({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(allStudentsProvider);

    return studentsAsync.when(
      data: (students) {
        final student =
            students.where((s) => s.id == studentId).firstOrNull;
        if (student == null) {
          return const Scaffold(
            body: Center(child: Text('Student not found')),
          );
        }
        return _DetailBody(student: student);
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.student});
  final StudentModel student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(student.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            color: AppColors.errorRed,
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Avatar
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                    colors: [AppColors.dragonRed, AppColors.darkCrimson]),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(student.initials,
                    style: AppTextStyles.displayMedium(color: Colors.white)),
              ),
            ).animate().scale(),
          ),
          const SizedBox(height: 12),
          Center(child: BeltRankBadge(rank: student.beltRank)),
          const SizedBox(height: 4),
          Center(
            child: Text(
              '${student.batch.toUpperCase()} BATCH',
              style:
                  AppTextStyles.caption(color: AppColors.darkTextSecondary),
            ),
          ),
          const SizedBox(height: 24),

          _Section(title: 'Profile', children: [
            _Row(icon: Icons.person_outline, label: 'Full Name', value: student.name),
            _Row(icon: Icons.email_outlined, label: 'Email', value: student.email),
            _Row(icon: Icons.phone_outlined, label: 'Phone', value: student.phone),
            _Row(
              icon: Icons.calendar_today_outlined,
              label: 'Join Date',
              value: DateFormatter.dayMonthYear(student.joinDate),
            ),
          ]),
          const SizedBox(height: 12),
          _Section(title: 'Fee Info', children: [
            _Row(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Monthly Fee',
              value: CurrencyFormatter.format(student.monthlyFee),
            ),
          ]),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text(
            'Remove ${student.name} permanently? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final repo = ref.read(teacherRepositoryProvider);
              await repo.deleteStudent(student.id, student.userId);
              ref.invalidate(allStudentsProvider);
              if (context.mounted) Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorRed,
                foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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

class _Row extends StatelessWidget {
  const _Row(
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
