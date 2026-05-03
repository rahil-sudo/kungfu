// lib/features/teacher/providers/teacher_attendance_provider.dart
// DragonFist — Riverpod providers for teacher-side attendance management.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../student/models/attendance_model.dart';
import 'teacher_provider.dart';

// Selected date for attendance
final selectedAttendanceDateProvider = StateProvider<DateTime>(
  (ref) => DateTime.now(),
);

// Attendance records for selected date
final teacherAttendanceProvider =
    FutureProvider.autoDispose<List<AttendanceModel>>((ref) async {
  final date = ref.watch(selectedAttendanceDateProvider);
  final repo = ref.read(teacherRepositoryProvider);
  return repo.fetchAttendanceForDate(date);
});

// Mutable map: studentId → "present" | "absent"
final attendanceStatusMapProvider =
    StateProvider.autoDispose<Map<String, String>>((ref) => {});

class AttendanceNotifier extends StateNotifier<AsyncValue<void>> {
  AttendanceNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<bool> submit({
    required DateTime date,
    required Map<String, String> statusMap,
    required String sessionType,
  }) async {
    state = const AsyncValue.loading();
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
      final repo = _ref.read(teacherRepositoryProvider);
      await repo.submitAttendance(
        date: date,
        studentStatusMap: statusMap,
        teacherUid: uid,
        sessionType: sessionType,
      );
      state = const AsyncValue.data(null);
      _ref.invalidate(teacherAttendanceProvider);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final attendanceNotifierProvider =
    StateNotifierProvider.autoDispose<AttendanceNotifier, AsyncValue<void>>(
  (ref) => AttendanceNotifier(ref),
);
