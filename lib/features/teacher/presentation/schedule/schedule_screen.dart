// lib/features/teacher/presentation/schedule/schedule_screen.dart
// DragonFist — Weekly schedule view for the teacher tab.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../providers/schedule_provider.dart';
import '../../../student/models/class_model.dart';
import 'add_class_sheet.dart';
import 'widgets/class_card.dart';
import 'widgets/week_day_strip.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekStart = ref.watch(selectedWeekProvider);
    final selectedDay = ref.watch(selectedScheduleDayProvider);
    final weekClassesAsync = ref.watch(weekClassesProvider);
    final dayClasses = ref.watch(dayClassesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddClassSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Week navigation ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    ref.read(selectedWeekProvider.notifier).state =
                        weekStart.subtract(const Duration(days: 7));
                  },
                ),
                Text(
                  '${DateFormatter.dayMonth(weekStart)} – ${DateFormatter.dayMonth(weekStart.add(const Duration(days: 6)))}',
                  style: AppTextStyles.titleLarge(),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    ref.read(selectedWeekProvider.notifier).state =
                        weekStart.add(const Duration(days: 7));
                  },
                ),
              ],
            ),
          ),

          // ── Day strip ─────────────────────────────────────────────────
          weekClassesAsync.when(
            data: (classes) => WeekDayStrip(
              weekStart: weekStart,
              selectedDay: selectedDay,
              classCountByDay: _buildCountMap(classes, weekStart),
              onDayTap: (day) {
                ref.read(selectedScheduleDayProvider.notifier).state = day;
              },
            ),
            loading: () => const SizedBox(height: 72),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const Divider(height: 1),

          // ── Classes for selected day ───────────────────────────────────
          Expanded(
            child: weekClassesAsync.when(
              data: (_) => dayClasses.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.sports_martial_arts,
                      title: 'No classes today',
                      message:
                          'Tap + to schedule a class for ${DateFormatter.dayMonth(selectedDay)}.',
                      actionLabel: 'Add Class',
                      onAction: () => _showAddClassSheet(context),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: dayClasses.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 10),
                      itemBuilder: (_, i) => ClassCard(
                        classModel: dayClasses[i],
                        onDelete: () =>
                            _confirmDelete(context, ref, dayClasses[i]),
                      ).animate(delay: (i * 50).ms).fadeIn(),
                    ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorStateWidget(message: e.toString()),
            ),
          ),
        ],
      ),
    );
  }

  Map<int, int> _buildCountMap(List<ClassModel> classes, DateTime weekStart) {
    final map = <int, int>{};
    for (final c in classes) {
      final dayIndex = c.date.difference(weekStart).inDays;
      map[dayIndex] = (map[dayIndex] ?? 0) + 1;
    }
    return map;
  }

  void _showAddClassSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddClassSheet(),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, ClassModel classModel) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text(
            'Remove ${classModel.sessionLabel} class on ${DateFormatter.dayMonth(classModel.date)}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref
                  .read(scheduleNotifierProvider.notifier)
                  .deleteClass(classModel.id);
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
