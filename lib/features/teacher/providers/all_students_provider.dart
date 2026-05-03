// lib/features/teacher/providers/all_students_provider.dart
// DragonFist — Riverpod providers for the full students list with filtering.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../student/models/student_model.dart';
import 'teacher_provider.dart';

// Batch filter: null = all
final selectedBatchFilterProvider = StateProvider<String?>((ref) => null);

// Search query
final studentSearchQueryProvider = StateProvider<String>((ref) => '');

// All students from Supabase
final allStudentsProvider =
    FutureProvider.autoDispose<List<StudentModel>>((ref) async {
  final batch = ref.watch(selectedBatchFilterProvider);
  final repo = ref.read(teacherRepositoryProvider);
  return repo.fetchAllStudents(batch: batch);
});

// Filtered by search query
final filteredStudentsProvider =
    Provider.autoDispose<List<StudentModel>>((ref) {
  final query = ref.watch(studentSearchQueryProvider).toLowerCase();
  final students = ref.watch(allStudentsProvider).valueOrNull ?? [];
  if (query.isEmpty) return students;
  return students.where((s) {
    return s.name.toLowerCase().contains(query) ||
        s.email.toLowerCase().contains(query) ||
        s.batch.toLowerCase().contains(query);
  }).toList();
});
