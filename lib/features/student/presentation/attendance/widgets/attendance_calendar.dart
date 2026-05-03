// lib/features/student/presentation/attendance/widgets/attendance_calendar.dart
// DragonFist — 7-column calendar grid showing colored attendance dots per day.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../models/attendance_model.dart';

class AttendanceCalendar extends StatelessWidget {
  const AttendanceCalendar({
    super.key,
    required this.month,
    required this.records,
  });

  final DateTime month;
  final List<AttendanceModel> records;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7; // 0=Sun, 1=Mon, …

    // Build lookup map: day → status
    final statusMap = <int, String>{};
    for (final r in records) {
      statusMap[r.date.day] = r.status;
    }

    final today = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month heading
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            DateFormatter.monthYear(month),
            style: AppTextStyles.headlineMedium(),
          ),
        ),
        // Weekday headers
        Row(
          children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']
              .map((d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: AppTextStyles.labelSmall(
                            color: AppColors.darkTextSecondary),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        // Calendar grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1,
          ),
          itemCount: startWeekday + daysInMonth,
          itemBuilder: (ctx, index) {
            if (index < startWeekday) return const SizedBox.shrink();
            final day = index - startWeekday + 1;
            final date = DateTime(month.year, month.month, day);
            final status = statusMap[day];
            final isFuture = date.isAfter(today);
            final isToday = DateFormatter.isSameDay(date, today);

            return _DayCell(
              day: day,
              status: status,
              isFuture: isFuture,
              isToday: isToday,
            );
          },
        ),
        // Legend
        const SizedBox(height: 12),
        const Row(
          children: [
            _LegendDot(color: AppColors.successGreen, label: 'Present'),
            SizedBox(width: 16),
            _LegendDot(color: AppColors.errorRed, label: 'Absent'),
            SizedBox(width: 16),
            _LegendDot(color: Colors.grey, label: 'No Class / Future'),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.status,
    required this.isFuture,
    required this.isToday,
  });

  final int day;
  final String? status;
  final bool isFuture;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    if (isFuture || status == null) {
      bgColor = Colors.grey.withValues(alpha: 0.15);
      textColor = Colors.grey;
    } else if (status == 'present') {
      bgColor = AppColors.successGreen.withValues(alpha: 0.2);
      textColor = AppColors.successGreen;
    } else {
      bgColor = AppColors.errorRed.withValues(alpha: 0.2);
      textColor = AppColors.errorRed;
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: isToday
            ? Border.all(color: AppColors.beltGold, width: 1.5)
            : null,
      ),
      child: Center(
        child: Text(
          '$day',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: AppTextStyles.caption(
                color: AppColors.darkTextSecondary)),
      ],
    );
  }
}
