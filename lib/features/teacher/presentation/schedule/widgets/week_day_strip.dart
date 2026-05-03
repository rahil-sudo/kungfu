// lib/features/teacher/presentation/schedule/widgets/week_day_strip.dart
// DragonFist — Horizontal 7-day selector strip for the schedule screen.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/date_formatter.dart';

class WeekDayStrip extends StatelessWidget {
  const WeekDayStrip({
    super.key,
    required this.weekStart,
    required this.selectedDay,
    required this.classCountByDay,
    required this.onDayTap,
  });

  final DateTime weekStart;
  final DateTime selectedDay;
  final Map<int, int> classCountByDay;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return SizedBox(
      height: 72,
      child: Row(
        children: List.generate(7, (i) {
          final day = weekStart.add(Duration(days: i));
          final isSelected = DateFormatter.isSameDay(day, selectedDay);
          final isToday = DateFormatter.isSameDay(day, today);
          final count = classCountByDay[i] ?? 0;

          return Expanded(
            child: GestureDetector(
              onTap: () => onDayTap(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.dragonRed
                      : isToday
                          ? AppColors.dragonRed.withValues(alpha: 0.1)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: isToday && !isSelected
                      ? Border.all(color: AppColors.dragonRed.withValues(alpha: 0.4))
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormatter.shortWeekday(day),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.white : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${day.day}',
                      style: GoogleFonts.rajdhani(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : null,
                      ),
                    ),
                    if (count > 0)
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white70
                              : AppColors.dragonRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
