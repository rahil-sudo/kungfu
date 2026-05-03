// lib/features/teacher/presentation/attendance/teacher_attendance_screen.dart
// DragonFist — Teacher attendance marking screen with date picker + batch filter.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../providers/all_students_provider.dart';
import '../../providers/teacher_attendance_provider.dart';

class TeacherAttendanceScreen extends ConsumerStatefulWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  ConsumerState<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState
    extends ConsumerState<TeacherAttendanceScreen> {
  String _sessionType = 'regular';

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedAttendanceDateProvider);
    final studentsAsync = ref.watch(allStudentsProvider);
    final statusMap = ref.watch(attendanceStatusMapProvider);
    final submitState = ref.watch(attendanceNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () => _pickDate(context, ref, selectedDate),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Date display + session type ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(context, ref, selectedDate),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.dragonRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.dragonRed.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event,
                              color: AppColors.dragonRed, size: 18),
                          const SizedBox(width: 8),
                          Text(DateFormatter.fullDate(selectedDate),
                              style: AppTextStyles.labelMedium(
                                  color: AppColors.dragonRed)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _sessionType,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                        value: 'regular', child: Text('Regular')),
                    DropdownMenuItem(
                        value: 'sparring', child: Text('Sparring')),
                    DropdownMenuItem(
                        value: 'conditioning',
                        child: Text('Conditioning')),
                  ],
                  onChanged: (v) => setState(() => _sessionType = v!),
                ),
              ],
            ),
          ),

          // ── Student attendance list ─────────────────────────────────────
          Expanded(
            child: studentsAsync.when(
              data: (students) => students.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.people_outline,
                      title: 'No students',
                      message: 'Add students first.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: students.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 6),
                      itemBuilder: (_, i) {
                        final s = students[i];
                        final status =
                            statusMap[s.id] ?? 'present';
                        return _AttendanceToggleTile(
                          name: s.name,
                          initials: s.initials,
                          batch: s.batch,
                          status: status,
                          onToggle: (newStatus) {
                            final map = Map<String, String>.from(
                                ref.read(attendanceStatusMapProvider));
                            map[s.id] = newStatus;
                            ref
                                .read(attendanceStatusMapProvider.notifier)
                                .state = map;
                          },
                        ).animate(delay: (i * 30).ms).fadeIn();
                      },
                    ),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorStateWidget(message: e.toString()),
            ),
          ),

          // ── Submit button ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: CustomButton(
              label: 'Submit Attendance',
              onPressed: () => _submit(context, ref, selectedDate, statusMap),
              isLoading: submitState.isLoading,
              icon: Icons.check_circle_outline,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate(
      BuildContext context, WidgetRef ref, DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      ref.read(selectedAttendanceDateProvider.notifier).state = picked;
      ref.read(attendanceStatusMapProvider.notifier).state = {};
    }
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    DateTime date,
    Map<String, String> statusMap,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    if (statusMap.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
            content: Text('Please mark attendance for at least one student.')),
      );
      return;
    }

    final success = await ref
        .read(attendanceNotifierProvider.notifier)
        .submit(
          date: date,
          statusMap: statusMap,
          sessionType: _sessionType,
        );

    if (mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
              success ? 'Attendance submitted!' : 'Failed to submit.'),
          backgroundColor:
              success ? AppColors.successGreen : AppColors.errorRed,
        ),
      );
    }
  }
}

class _AttendanceToggleTile extends StatelessWidget {
  const _AttendanceToggleTile({
    required this.name,
    required this.initials,
    required this.batch,
    required this.status,
    required this.onToggle,
  });

  final String name;
  final String initials;
  final String batch;
  final String status;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPresent = status == 'present';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isPresent
              ? AppColors.successGreen.withValues(alpha: 0.3)
              : AppColors.errorRed.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.dragonRed.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(initials,
                  style: AppTextStyles.labelMedium(
                      color: AppColors.dragonRed)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.labelMedium()),
                Text(batch.toUpperCase(),
                    style: AppTextStyles.caption(
                        color: AppColors.darkTextSecondary)),
              ],
            ),
          ),
          Row(
            children: [
              _StatusButton(
                label: 'P',
                active: isPresent,
                color: AppColors.successGreen,
                onTap: () => onToggle('present'),
              ),
              const SizedBox(width: 6),
              _StatusButton(
                label: 'A',
                active: !isPresent,
                color: AppColors.errorRed,
                onTap: () => onToggle('absent'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: active ? color : color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.labelMedium(
                color: active ? Colors.white : color),
          ),
        ),
      ),
    );
  }
}
