// lib/features/teacher/presentation/students/widgets/student_list_tile.dart
// DragonFist — Student row tile for the teacher students list.

import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/belt_rank_badge.dart';

import '../../../../student/models/student_model.dart';

class StudentListTile extends StatelessWidget {
  const StudentListTile({
    super.key,
    required this.student,
    required this.onTap,
  });

  final StudentModel student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white10
                : Colors.black.withValues(alpha: 0.07),
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: RadialGradient(colors: [
                  AppColors.dragonRed.withValues(alpha: 0.8),
                  AppColors.darkCrimson,
                ]),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  student.initials,
                  style: AppTextStyles.labelLarge(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.name, style: AppTextStyles.labelLarge()),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        student.batch.toUpperCase(),
                        style: AppTextStyles.caption(
                            color: AppColors.darkTextSecondary),
                      ),
                      const Text('  ·  ',
                          style: TextStyle(color: Colors.grey)),
                      BeltRankBadge(rank: student.beltRank, small: true),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}
