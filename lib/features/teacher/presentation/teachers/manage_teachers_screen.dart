// lib/features/teacher/presentation/teachers/manage_teachers_screen.dart
// DragonFist — Screen listing all registered teachers with add/delete actions.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../providers/teacher_provider.dart';
import '../../providers/teachers_list_provider.dart';
import 'add_teacher_sheet.dart';

class ManageTeachersScreen extends ConsumerWidget {
  const ManageTeachersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teachersAsync = ref.watch(allTeachersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Teachers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            tooltip: 'Add Teacher',
            onPressed: () => _showAddSheet(context),
          ),
        ],
      ),
      body: teachersAsync.when(
        data: (teachers) => teachers.isEmpty
            ? const EmptyStateWidget(
                icon: Icons.school_outlined,
                title: 'No teachers yet',
                message: 'Tap the + button to add your first teacher.',
              )
            : ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: teachers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _TeacherTile(
                  teacher: teachers[i],
                  onDelete: () => _confirmDelete(context, ref, teachers[i]),
                )
                    .animate(delay: (i * 40).ms)
                    .fadeIn()
                    .slideX(begin: 0.05),
              ),
        loading: () => _shimmer(),
        error: (e, _) => ErrorStateWidget(message: e.toString()),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        backgroundColor: AppColors.dragonRed,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Teacher'),
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTeacherSheet(),
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> teacher,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Teacher'),
        content: Text(
          'Remove ${teacher['name']} from the system? '
          'This will delete their account permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final repo = ref.read(teacherRepositoryProvider);
                await repo.deleteTeacher(teacher['id'] as String);
                ref.invalidate(allTeachersProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Teacher removed.'),
                      backgroundColor: AppColors.successGreen,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: AppColors.errorRed,
                    ),
                  );
                }
              }
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  Widget _shimmer() {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (_, __) => Container(
          height: 72,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

// ── Teacher tile ─────────────────────────────────────────────────────────────

class _TeacherTile extends StatelessWidget {
  const _TeacherTile({
    required this.teacher,
    required this.onDelete,
  });

  final Map<String, dynamic> teacher;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = teacher['name'] as String? ?? 'Unknown';
    final email = teacher['email'] as String? ?? '';
    final phone = teacher['phone'] as String? ?? '';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : '?';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.07),
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.dragonRed.withValues(alpha: 0.15),
          child: Text(
            initials,
            style: AppTextStyles.titleMedium(color: AppColors.dragonRed),
          ),
        ),
        title: Text(name, style: AppTextStyles.titleSmall()),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (email.isNotEmpty)
              Text(email,
                  style: AppTextStyles.bodySmall(
                      color: AppColors.darkTextSecondary)),
            if (phone.isNotEmpty)
              Text(phone,
                  style: AppTextStyles.bodySmall(
                      color: AppColors.darkTextSecondary)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.dragonRed.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Teacher',
                style:
                    AppTextStyles.labelSmall(color: AppColors.dragonRed),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: AppColors.errorRed, size: 20),
              tooltip: 'Remove teacher',
              onPressed: onDelete,
            ),
          ],
        ),
        isThreeLine: phone.isNotEmpty,
      ),
    );
  }
}
