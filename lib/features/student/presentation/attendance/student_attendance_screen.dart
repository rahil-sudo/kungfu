// lib/features/student/presentation/attendance/student_attendance_screen.dart
// DragonFist — Student attendance screen with month selector and calendar grid.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../providers/attendance_provider.dart';
import 'widgets/attendance_calendar.dart';

class StudentAttendanceScreen extends ConsumerWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedAttendanceMonthProvider);
    final attendanceAsync = ref.watch(studentAttendanceProvider);
    final stats = ref.watch(attendanceStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Month selector chips ───────────────────────────────────────
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 12,
                itemBuilder: (ctx, i) {
                  final month =
                      DateTime(selectedMonth.year, i + 1);
                  final isSelected = selectedMonth.month == i + 1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        DateFormatter.monthYear(month).split(' ')[0],
                        style: AppTextStyles.labelMedium(
                          color: isSelected
                              ? Colors.white
                              : AppColors.darkTextSecondary,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.dragonRed,
                      onSelected: (_) {
                        ref
                            .read(selectedAttendanceMonthProvider.notifier)
                            .state = month;
                      },
                    ),
                  );
                },
              ),
            ),

            // ── Summary row ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _StatChip(
                    label: 'Present',
                    value: '${stats['present']}',
                    color: AppColors.successGreen,
                  ),
                  const SizedBox(width: 8),
                  _StatChip(
                    label: 'Total',
                    value: '${stats['total']}',
                    color: AppColors.infoBlue,
                  ),
                  const SizedBox(width: 8),
                  _StatChip(
                    label: 'Attendance',
                    value: '${stats['percentage']}%',
                    color: AppColors.beltGold,
                  ),
                ],
              ).animate().fadeIn(delay: 100.ms),
            ),

            // ── Calendar ───────────────────────────────────────────────────
            attendanceAsync.when(
              data: (records) => Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      AttendanceCalendar(
                        month: selectedMonth,
                        records: records,
                      ).animate().fadeIn(delay: 150.ms),
                      const SizedBox(height: 16),
                      // ── Attendance list ────────────────────────────────
                      ...records.reversed.map((r) => _AttendanceTile(record: r)
                          .animate()
                          .fadeIn()
                          .slideX(begin: 0.05)),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              loading: () =>
                  const Expanded(child: Center(child: CircularProgressIndicator())),
              error: (e, _) => Expanded(
                  child: Center(child: Text(e.toString()))),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(value,
                style:
                    AppTextStyles.headlineMedium(color: color)),
            Text(label,
                style: AppTextStyles.caption(
                    color: AppColors.darkTextSecondary)),
          ],
        ),
      ),
    );
  }
}

class _AttendanceTile extends StatelessWidget {
  const _AttendanceTile({required this.record});
  final dynamic record;

  @override
  Widget build(BuildContext context) {
    final isPresent = record.status == 'present';
    final color = isPresent ? AppColors.successGreen : AppColors.errorRed;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(
              isPresent ? Icons.check : Icons.close,
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormatter.fullDate(record.date),
                  style: AppTextStyles.labelMedium(),
                ),
                Text(
                  record.sessionType.toString().toUpperCase(),
                  style: AppTextStyles.caption(
                      color: AppColors.darkTextSecondary),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              isPresent ? 'Present' : 'Absent',
              style: AppTextStyles.labelSmall(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
