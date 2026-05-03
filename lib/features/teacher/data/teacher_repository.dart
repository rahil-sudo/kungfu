// lib/features/teacher/data/teacher_repository.dart
// DragonFist — Supabase data repository for teacher/admin operations.
// Includes CRUD for students, teachers, attendance batch writes, schedules, and activities.

import 'dart:developer';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../student/models/student_model.dart';
import '../../student/models/attendance_model.dart';
import '../../student/models/class_model.dart';
import '../../student/models/activity_model.dart';

const _uuid = Uuid();

class TeacherRepository {
  TeacherRepository(this._client);

  final SupabaseClient _client;

  // ── All students ───────────────────────────────────────────────────────
  Future<List<StudentModel>> fetchAllStudents({String? batch}) async {
    try {
      var query = _client.from('students').select(
            '*, users(name, email, phone, profile_pic)',
          );

      if (batch != null) {
        query = query.eq('batch', batch) as dynamic;
      }

      final data = await query.order('created_at', ascending: false);

      return (data as List).map((e) {
        final map = e as Map<String, dynamic>;
        final user = map['users'] as Map<String, dynamic>? ?? {};
        return StudentModel.fromMap({
          ...map,
          'name': user['name'],
          'email': user['email'],
          'phone': user['phone'],
          'profile_pic': user['profile_pic'],
        });
      }).toList();
    } catch (e) {
      log('TeacherRepository.fetchAllStudents: $e', name: 'TeacherRepo');
      return [];
    }
  }

  // ── Add student ────────────────────────────────────────────────────────
  /// Creates a Supabase Auth user and inserts records into `users` + `students`.
  Future<void> addStudent({
    required String name,
    required String email,
    required String phone,
    required String batch,
    required String beltRank,
    required DateTime joinDate,
    required double monthlyFee,
    String tempPassword = 'DragonFist@123',
  }) async {
    try {
      // Create auth user via admin API (requires service role key in production)
      // For MVP: create user record with a known temp password
      final authResponse = await _client.auth.admin.createUser(
        AdminUserAttributes(
          email: email,
          password: tempPassword,
          emailConfirm: true,
        ),
      );
      final uid = authResponse.user?.id;
      if (uid == null) throw Exception('Failed to create auth user');

      // Insert into users table
      await _client.from('users').insert({
        'id': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': 'student',
      });

      // Insert into students table
      await _client.from('students').insert({
        'id': _uuid.v4(),
        'user_id': uid,
        'batch': batch,
        'belt_rank': beltRank,
        'join_date': joinDate.toIso8601String().split('T')[0],
        'monthly_fee': monthlyFee,
      });
    } catch (e) {
      log('TeacherRepository.addStudent: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  // ── Teachers ───────────────────────────────────────────────────────────
  /// Fetch all users with role = 'teacher'.
  Future<List<Map<String, dynamic>>> fetchAllTeachers() async {
    try {
      final data = await _client
          .from('users')
          .select()
          .eq('role', 'teacher')
          .order('created_at', ascending: false);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      log('TeacherRepository.fetchAllTeachers: $e', name: 'TeacherRepo');
      return [];
    }
  }

  /// Creates a Supabase Auth user and inserts a row into `users` with role='teacher'.
  Future<void> addTeacher({
    required String name,
    required String email,
    required String phone,
    String tempPassword = 'DragonFist@123',
  }) async {
    try {
      final authResponse = await _client.auth.admin.createUser(
        AdminUserAttributes(
          email: email,
          password: tempPassword,
          emailConfirm: true,
        ),
      );
      final uid = authResponse.user?.id;
      if (uid == null) throw Exception('Failed to create auth user');

      await _client.from('users').insert({
        'id': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': 'teacher',
      });
    } catch (e) {
      log('TeacherRepository.addTeacher: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  /// Delete a teacher (removes auth user + users row).
  Future<void> deleteTeacher(String userId) async {
    try {
      await _client.from('users').delete().eq('id', userId);
      await _client.auth.admin.deleteUser(userId);
    } catch (e) {
      log('TeacherRepository.deleteTeacher: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  // ── Update student ─────────────────────────────────────────────────────
  Future<void> updateStudent(StudentModel student) async {
    try {
      await _client.from('students').update({
        'batch': student.batch,
        'belt_rank': student.beltRank,
        'monthly_fee': student.monthlyFee,
      }).eq('user_id', student.userId);

      await _client.from('users').update({
        'name': student.name,
        'phone': student.phone,
      }).eq('id', student.userId);
    } catch (e) {
      log('TeacherRepository.updateStudent: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  // ── Delete student ─────────────────────────────────────────────────────
  Future<void> deleteStudent(String studentId, String userId) async {
    try {
      await _client.from('students').delete().eq('id', studentId);
      await _client.from('users').delete().eq('id', userId);
      await _client.auth.admin.deleteUser(userId);
    } catch (e) {
      log('TeacherRepository.deleteStudent: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  // ── Attendance ─────────────────────────────────────────────────────────
  /// Fetch attendance records for a specific date (all students).
  Future<List<AttendanceModel>> fetchAttendanceForDate(DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final data = await _client
          .from('attendance')
          .select()
          .eq('date', dateStr);

      return (data as List)
          .map((e) => AttendanceModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('TeacherRepository.fetchAttendanceForDate: $e', name: 'TeacherRepo');
      return [];
    }
  }

  /// Batch write attendance for multiple students on a given date.
  Future<void> submitAttendance({
    required DateTime date,
    required Map<String, String> studentStatusMap, // studentId → status
    required String teacherUid,
    required String sessionType,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      final records = studentStatusMap.entries.map((e) => {
            'id': _uuid.v4(),
            'student_id': e.key,
            'date': dateStr,
            'status': e.value,
            'marked_by': teacherUid,
            'session_type': sessionType,
          }).toList();

      // Upsert so re-submission overwrites previous records for the day
      await _client.from('attendance').upsert(
            records,
            onConflict: 'student_id,date',
          );
    } catch (e) {
      log('TeacherRepository.submitAttendance: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  // ── Classes / Schedule ─────────────────────────────────────────────────
  Future<List<ClassModel>> fetchClassesForWeek(DateTime weekStart) async {
    try {
      final start = weekStart.toIso8601String().split('T')[0];
      final end = weekStart.add(const Duration(days: 6)).toIso8601String().split('T')[0];
      final data = await _client
          .from('classes')
          .select()
          .gte('date', start)
          .lte('date', end)
          .order('date');

      return (data as List)
          .map((e) => ClassModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('TeacherRepository.fetchClassesForWeek: $e', name: 'TeacherRepo');
      return [];
    }
  }

  Future<ClassModel> addClass(ClassModel model) async {
    try {
      final id = _uuid.v4();
      final map = model.toMap()..['id'] = id;
      await _client.from('classes').insert(map);
      return ClassModel.fromMap({...model.toMap(), 'id': id});
    } catch (e) {
      log('TeacherRepository.addClass: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  Future<void> deleteClass(String classId) async {
    try {
      await _client.from('classes').delete().eq('id', classId);
    } catch (e) {
      log('TeacherRepository.deleteClass: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  // ── Activities ─────────────────────────────────────────────────────────
  Future<List<ActivityModel>> fetchActivities() async {
    try {
      final data = await _client
          .from('activities')
          .select()
          .order('date', ascending: false);
      return (data as List)
          .map((e) => ActivityModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('TeacherRepository.fetchActivities: $e', name: 'TeacherRepo');
      return [];
    }
  }

  Future<void> addActivity(ActivityModel activity) async {
    try {
      await _client.from('activities').insert(activity.toMap());
    } catch (e) {
      log('TeacherRepository.addActivity: $e', name: 'TeacherRepo');
      rethrow;
    }
  }

  // ── Dashboard stats ────────────────────────────────────────────────────
  Future<Map<String, dynamic>> fetchDashboardStats() async {
    try {
      final students = await _client.from('students').select('id');
      final now = DateTime.now();
      final weekStart =
          now.subtract(Duration(days: now.weekday - 1));
      final weekStartStr = weekStart.toIso8601String().split('T')[0];
      final classes = await _client
          .from('classes')
          .select('id')
          .gte('date', weekStartStr);
      final pendingFees = await _client
          .from('fees')
          .select('amount')
          .inFilter('status', ['pending', 'overdue']);

      final totalPending = (pendingFees as List)
          .fold<double>(0, (sum, f) => sum + ((f['amount'] as num).toDouble()));

      return {
        'totalStudents': (students as List).length,
        'classesThisWeek': (classes as List).length,
        'pendingFees': totalPending,
      };
    } catch (e) {
      log('TeacherRepository.fetchDashboardStats: $e', name: 'TeacherRepo');
      return {'totalStudents': 0, 'classesThisWeek': 0, 'pendingFees': 0.0};
    }
  }
}
