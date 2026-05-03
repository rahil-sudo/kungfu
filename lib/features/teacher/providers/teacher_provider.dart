// lib/features/teacher/providers/teacher_provider.dart
// DragonFist — Riverpod provider for the TeacherRepository.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/teacher_repository.dart';

final teacherRepositoryProvider = Provider<TeacherRepository>(
  (ref) => TeacherRepository(ref.watch(supabaseClientProvider)),
);

// Dashboard stats
final dashboardStatsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final repo = ref.read(teacherRepositoryProvider);
  return repo.fetchDashboardStats();
});
