// lib/features/teacher/presentation/schedule/widgets/class_card.dart
// DragonFist — Class card widget for the schedule screen.

import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../student/models/class_model.dart';

class ClassCard extends StatelessWidget {
  const ClassCard({
    super.key,
    required this.classModel,
    required this.onDelete,
  });

  final ClassModel classModel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (color, icon) = switch (classModel.sessionType) {
      'sparring' => (AppColors.warningAmber, Icons.sports_kabaddi),
      'conditioning' => (AppColors.infoBlue, Icons.fitness_center),
      _ => (AppColors.dragonRed, Icons.sports_martial_arts),
    };

    return GestureDetector(
      onLongPress: onDelete,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.07)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(classModel.sessionLabel,
                      style: AppTextStyles.labelLarge()),
                  const SizedBox(height: 3),
                  Text(
                    classModel.batch.toUpperCase(),
                    style: AppTextStyles.caption(
                        color: AppColors.darkTextSecondary),
                  ),
                  if (classModel.notes.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      classModel.notes,
                      style: AppTextStyles.caption(
                          color: AppColors.darkTextSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(classModel.startTime,
                    style: AppTextStyles.labelLarge(color: color)),
                Text('– ${classModel.endTime}',
                    style: AppTextStyles.caption(
                        color: AppColors.darkTextSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
