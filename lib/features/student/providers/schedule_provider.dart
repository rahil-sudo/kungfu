// lib/features/student/providers/schedule_provider.dart
// DragonFist — Riverpod provider for upcoming classes.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/class_model.dart';
import 'student_provider.dart';

final upcomingClassesProvider =
    FutureProvider.autoDispose<List<ClassModel>>((ref) async {
  final student = await ref.watch(currentStudentProvider.future);
  if (student == null) return [];
  final repo = ref.read(studentRepositoryProvider);
  return repo.fetchUpcomingClasses(batch: student.batch, limit: 5);
});
