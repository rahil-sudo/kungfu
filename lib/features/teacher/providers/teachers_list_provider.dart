// lib/features/teacher/providers/teachers_list_provider.dart
// DragonFist — Riverpod provider for the list of all registered teachers.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'teacher_provider.dart';

/// Fetches all users with role = 'teacher' from Supabase.
final allTeachersProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.read(teacherRepositoryProvider);
  return repo.fetchAllTeachers();
});
