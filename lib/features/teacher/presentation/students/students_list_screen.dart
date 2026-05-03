// lib/features/teacher/presentation/students/students_list_screen.dart
// DragonFist — Teacher students list with search, batch filter, and add student FAB.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../providers/all_students_provider.dart';
import 'add_student_sheet.dart';
import 'student_detail_screen.dart';
import 'widgets/student_list_tile.dart';

class StudentsListScreen extends ConsumerWidget {
  const StudentsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(allStudentsProvider);
    final filtered = ref.watch(filteredStudentsProvider);
    final selectedBatch = ref.watch(selectedBatchFilterProvider);
    final query = ref.watch(studentSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Students'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => _showAddStudentSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name, email…',
                prefixIcon:
                    const Icon(Icons.search, size: 20),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => ref
                            .read(studentSearchQueryProvider.notifier)
                            .state = '',
                      )
                    : null,
              ),
              onChanged: (v) => ref
                  .read(studentSearchQueryProvider.notifier)
                  .state = v,
            ),
          ),
          const SizedBox(height: 10),

          // ── Batch filter chips ─────────────────────────────────────────
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final batch in [
                  null,
                  'morning',
                  'evening',
                  'weekend'
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        batch == null
                            ? 'All'
                            : '${batch[0].toUpperCase()}${batch.substring(1)}',
                        style: AppTextStyles.labelMedium(
                          color: selectedBatch == batch
                              ? Colors.white
                              : AppColors.darkTextSecondary,
                        ),
                      ),
                      selected: selectedBatch == batch,
                      selectedColor: AppColors.dragonRed,
                      onSelected: (_) => ref
                          .read(selectedBatchFilterProvider.notifier)
                          .state = batch,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── Student list ───────────────────────────────────────────────
          Expanded(
            child: studentsAsync.when(
              data: (_) => filtered.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.people_outline,
                      title: 'No students found',
                      message:
                          'Try a different search or add a new student.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) => StudentListTile(
                        student: filtered[i],
                        onTap: () => _openDetail(context, filtered[i].id),
                      )
                          .animate(delay: (i * 40).ms)
                          .fadeIn()
                          .slideX(begin: 0.05),
                    ),
              loading: () => _shimmer(),
              error: (e, _) => ErrorStateWidget(message: e.toString()),
            ),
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
        itemCount: 8,
        itemBuilder: (_, __) => Container(
          height: 70,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void _showAddStudentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddStudentSheet(),
    );
  }

  void _openDetail(BuildContext context, String studentId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudentDetailScreen(studentId: studentId),
      ),
    );
  }
}
