// lib/features/student/data/student_repository.dart
// DragonFist — Supabase data repository for student-scoped queries.
// All methods are wrapped in try/catch with developer.log error reporting.

import 'dart:developer';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/attendance_model.dart';
import '../models/class_model.dart';
import '../models/fee_model.dart';
import '../models/student_model.dart';
import '../models/activity_model.dart';

class StudentRepository {
  StudentRepository(this._client);

  final SupabaseClient _client;

  // ── Student profile ────────────────────────────────────────────────────
  Future<StudentModel?> fetchStudentProfile(String uid) async {
    try {
      final data = await _client
          .from('students')
          .select('*, users(name, email, phone, profile_pic)')
          .eq('user_id', uid)
          .maybeSingle();

      if (data == null) return null;

      // Flatten joined user fields
      final user = data['users'] as Map<String, dynamic>? ?? {};
      final flat = {
        ...data,
        'name': user['name'],
        'email': user['email'],
        'phone': user['phone'],
        'profile_pic': user['profile_pic'],
      };
      return StudentModel.fromMap(flat);
    } catch (e) {
      log('StudentRepository.fetchStudentProfile: $e', name: 'StudentRepo');
      return null;
    }
  }

  // ── Attendance ─────────────────────────────────────────────────────────
  /// Fetch all attendance records for a student within a given month.
  Future<List<AttendanceModel>> fetchMonthAttendance({
    required String studentId,
    required DateTime month,
  }) async {
    try {
      final start =
          DateTime(month.year, month.month, 1).toIso8601String().split('T')[0];
      final end = DateTime(month.year, month.month + 1, 0)
          .toIso8601String()
          .split('T')[0];

      final data = await _client
          .from('attendance')
          .select()
          .eq('student_id', studentId)
          .gte('date', start)
          .lte('date', end)
          .order('date');

      return (data as List)
          .map((e) => AttendanceModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('StudentRepository.fetchMonthAttendance: $e', name: 'StudentRepo');
      return [];
    }
  }

  // ── Fees ───────────────────────────────────────────────────────────────
  Future<List<FeeModel>> fetchFees(String studentId) async {
    try {
      final data = await _client
          .from('fees')
          .select()
          .eq('student_id', studentId)
          .order('due_date', ascending: false);

      return (data as List)
          .map((e) => FeeModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('StudentRepository.fetchFees: $e', name: 'StudentRepo');
      return [];
    }
  }

  // ── Upcoming Classes ───────────────────────────────────────────────────
  Future<List<ClassModel>> fetchUpcomingClasses({
    required String batch,
    int limit = 5,
  }) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      final data = await _client
          .from('classes')
          .select()
          .eq('batch', batch)
          .gte('date', today)
          .order('date')
          .limit(limit);

      return (data as List)
          .map((e) => ClassModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('StudentRepository.fetchUpcomingClasses: $e', name: 'StudentRepo');
      return [];
    }
  }

  // ── Activities ─────────────────────────────────────────────────────────
  Future<List<ActivityModel>> fetchActivities({int limit = 10}) async {
    try {
      final data = await _client
          .from('activities')
          .select()
          .order('date', ascending: false)
          .limit(limit);

      return (data as List)
          .map((e) => ActivityModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('StudentRepository.fetchActivities: $e', name: 'StudentRepo');
      return [];
    }
  }
}
