// lib/features/student/providers/fees_provider.dart
// DragonFist — Riverpod providers for student fee records.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/fee_model.dart';
import 'student_provider.dart';

final studentFeesProvider =
    FutureProvider.autoDispose<List<FeeModel>>((ref) async {
  final student = await ref.watch(currentStudentProvider.future);
  if (student == null) return [];
  final repo = ref.read(studentRepositoryProvider);
  return repo.fetchFees(student.id);
});

/// Returns the most recent (current-month) fee record.
final currentMonthFeeProvider = Provider.autoDispose<FeeModel?>((ref) {
  final fees = ref.watch(studentFeesProvider).valueOrNull ?? [];
  if (fees.isEmpty) return null;
  return fees.first; // ordered by due_date desc
});

/// Returns true if any fee is overdue.
final hasOverdueFeeProvider = Provider.autoDispose<bool>((ref) {
  final fees = ref.watch(studentFeesProvider).valueOrNull ?? [];
  return fees.any((f) => f.isOverdue);
});
