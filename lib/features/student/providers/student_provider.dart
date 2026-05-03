// lib/features/student/providers/student_provider.dart
// DragonFist — Riverpod providers for student profile and repository.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/student_repository.dart';
import '../models/student_model.dart';

// ── Repository provider ────────────────────────────────────────────────────
final studentRepositoryProvider = Provider<StudentRepository>(
  (ref) => StudentRepository(ref.watch(supabaseClientProvider)),
);

// ── Current student profile ────────────────────────────────────────────────
final currentStudentProvider = FutureProvider.autoDispose<StudentModel?>((ref) async {
  final uid = Supabase.instance.client.auth.currentUser?.id;
  if (uid == null) return null;
  final repo = ref.read(studentRepositoryProvider);
  return repo.fetchStudentProfile(uid);
});
