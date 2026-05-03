// lib/features/student/providers/activities_provider.dart
// DragonFist — Riverpod provider for extra activities.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/activity_model.dart';
import 'student_provider.dart';

final activitiesProvider =
    FutureProvider.autoDispose<List<ActivityModel>>((ref) async {
  final repo = ref.read(studentRepositoryProvider);
  return repo.fetchActivities(limit: 10);
});
