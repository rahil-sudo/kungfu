// lib/features/student/presentation/home/widgets/upcoming_class_tile.dart
// DragonFist — List tile for an upcoming class entry.

import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../models/class_model.dart';

class UpcomingClassTile extends StatelessWidget {
  const UpcomingClassTile({super.key, required this.classModel});

  final ClassModel classModel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (typeColor, typeIcon) = switch (classModel.sessionType) {
      'sparring' => (AppColors.warningAmber, Icons.sports_kabaddi),
      'conditioning' => (AppColors.infoBlue, Icons.fitness_center),
      _ => (AppColors.dragonRed, Icons.sports_martial_arts),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(typeIcon, color: typeColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(classModel.sessionLabel,
                    style: AppTextStyles.labelLarge()),
                const SizedBox(height: 2),
                Text(
                  '${classModel.batch.toUpperCase()} · ${DateFormatter.dayMonth(classModel.date)}',
                  style: AppTextStyles.bodySmall(
                      color: AppColors.darkTextSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(classModel.startTime,
                  style: AppTextStyles.labelLarge(color: typeColor)),
              Text('to ${classModel.endTime}',
                  style: AppTextStyles.caption(
                      color: AppColors.darkTextSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
