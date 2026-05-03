// lib/features/student/providers/attendance_provider.dart
// DragonFist — Riverpod provider for student attendance data.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/attendance_model.dart';
import 'student_provider.dart';

// Selected month for attendance calendar
final selectedAttendanceMonthProvider = StateProvider<DateTime>(
  (ref) => DateTime.now(),
);

// Attendance records for the selected month
final studentAttendanceProvider =
    FutureProvider.autoDispose<List<AttendanceModel>>((ref) async {
  final student = await ref.watch(currentStudentProvider.future);
  if (student == null) return [];
  final month = ref.watch(selectedAttendanceMonthProvider);
  final repo = ref.read(studentRepositoryProvider);
  return repo.fetchMonthAttendance(studentId: student.id, month: month);
});

// Computed attendance stats
final attendanceStatsProvider = Provider.autoDispose<Map<String, dynamic>>((ref) {
  final attendanceAsync = ref.watch(studentAttendanceProvider);
  return attendanceAsync.when(
    data: (records) {
      final total = records.length;
      final present = records.where((r) => r.isPresent).length;
      final pct = total > 0 ? (present / total * 100).round() : 0;
      return {'total': total, 'present': present, 'percentage': pct};
    },
    loading: () => {'total': 0, 'present': 0, 'percentage': 0},
    error: (_, __) => {'total': 0, 'present': 0, 'percentage': 0},
  );
});
