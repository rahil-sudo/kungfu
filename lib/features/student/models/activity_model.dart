// lib/features/student/models/activity_model.dart
// DragonFist — Extra activities / events model.

import 'package:equatable/equatable.dart';

class ActivityModel extends Equatable {
  const ActivityModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.imageUrl,
    required this.createdBy,
  });

  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String? imageUrl;
  final String createdBy;

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
      imageUrl: map['image_url'] as String?,
      createdBy: map['created_by'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'date': date.toIso8601String().split('T')[0],
        'image_url': imageUrl,
        'created_by': createdBy,
      };

  @override
  List<Object?> get props => [id, title, date];
}
