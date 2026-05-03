// lib/features/teacher/providers/schedule_provider.dart
// DragonFist — Riverpod providers for class schedule (teacher view).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../student/models/class_model.dart';
import 'teacher_provider.dart';

// Currently selected week start (Monday)
final selectedWeekProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return now.subtract(Duration(days: now.weekday - 1));
});

final weekClassesProvider =
    FutureProvider.autoDispose<List<ClassModel>>((ref) async {
  final weekStart = ref.watch(selectedWeekProvider);
  final repo = ref.read(teacherRepositoryProvider);
  return repo.fetchClassesForWeek(weekStart);
});

// Classes for a specific selected day
final selectedScheduleDayProvider = StateProvider<DateTime>(
  (ref) => DateTime.now(),
);

final dayClassesProvider = Provider.autoDispose<List<ClassModel>>((ref) {
  final selectedDay = ref.watch(selectedScheduleDayProvider);
  final allClasses = ref.watch(weekClassesProvider).valueOrNull ?? [];
  return allClasses.where((c) {
    return c.date.year == selectedDay.year &&
        c.date.month == selectedDay.month &&
        c.date.day == selectedDay.day;
  }).toList();
});

// Schedule mutation notifier
class ScheduleNotifier extends StateNotifier<AsyncValue<void>> {
  ScheduleNotifier(this._ref) : super(const AsyncValue.data(null));
  final Ref _ref;

  Future<bool> addClass(ClassModel model) async {
    state = const AsyncValue.loading();
    try {
      final repo = _ref.read(teacherRepositoryProvider);
      await repo.addClass(model);
      state = const AsyncValue.data(null);
      _ref.invalidate(weekClassesProvider);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> deleteClass(String classId) async {
    state = const AsyncValue.loading();
    try {
      final repo = _ref.read(teacherRepositoryProvider);
      await repo.deleteClass(classId);
      state = const AsyncValue.data(null);
      _ref.invalidate(weekClassesProvider);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final scheduleNotifierProvider =
    StateNotifierProvider.autoDispose<ScheduleNotifier, AsyncValue<void>>(
  (ref) => ScheduleNotifier(ref),
);
