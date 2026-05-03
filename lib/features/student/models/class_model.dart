// lib/features/student/models/class_model.dart
// DragonFist — Scheduled class model.

import 'package:equatable/equatable.dart';

class ClassModel extends Equatable {
  const ClassModel({
    required this.id,
    required this.batch,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.sessionType,
    this.notes = '',
    required this.createdBy,
  });

  final String id;
  final String batch;
  final DateTime date;
  final String startTime; // "HH:MM" 24-hour
  final String endTime;
  final String sessionType; // "regular" | "sparring" | "conditioning"
  final String notes;
  final String createdBy;

  factory ClassModel.fromMap(Map<String, dynamic> map) {
    return ClassModel(
      id: map['id'] as String,
      batch: map['batch'] as String,
      date: DateTime.parse(map['date'] as String),
      startTime: map['start_time'] as String? ?? '06:00',
      endTime: map['end_time'] as String? ?? '07:30',
      sessionType: map['session_type'] as String? ?? 'regular',
      notes: map['notes'] as String? ?? '',
      createdBy: map['created_by'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'batch': batch,
        'date': date.toIso8601String().split('T')[0],
        'start_time': startTime,
        'end_time': endTime,
        'session_type': sessionType,
        'notes': notes,
        'created_by': createdBy,
      };

  String get displayTime => '$startTime – $endTime';

  String get sessionLabel => switch (sessionType) {
        'sparring' => 'Sparring',
        'conditioning' => 'Conditioning',
        _ => 'Regular',
      };

  @override
  List<Object?> get props => [id, batch, date, sessionType];
}
