// lib/features/student/models/attendance_model.dart
// DragonFist — Attendance record model.

import 'package:equatable/equatable.dart';

class AttendanceModel extends Equatable {
  const AttendanceModel({
    required this.id,
    required this.studentId,
    required this.date,
    required this.status,
    required this.markedBy,
    required this.sessionType,
  });

  final String id;
  final String studentId;
  final DateTime date;
  final String status; // "present" | "absent"
  final String markedBy; // teacher uid
  final String sessionType; // "regular" | "sparring" | "conditioning"

  bool get isPresent => status == 'present';

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] as String,
      studentId: map['student_id'] as String,
      date: DateTime.parse(map['date'] as String),
      status: map['status'] as String? ?? 'absent',
      markedBy: map['marked_by'] as String? ?? '',
      sessionType: map['session_type'] as String? ?? 'regular',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'student_id': studentId,
        'date': date.toIso8601String().split('T')[0],
        'status': status,
        'marked_by': markedBy,
        'session_type': sessionType,
      };

  @override
  List<Object?> get props => [id, studentId, date, status];
}
