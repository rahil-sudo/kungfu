// lib/features/student/models/student_model.dart
// DragonFist — Student data model (maps to Supabase `students` table).

import 'package:equatable/equatable.dart';

class StudentModel extends Equatable {
  const StudentModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.batch,
    required this.beltRank,
    required this.joinDate,
    required this.monthlyFee,
    this.profilePic,
    this.fcmToken,
  });

  final String id;
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String batch; // "morning" | "evening" | "weekend"
  final String beltRank; // "white" | "yellow" | … | "black"
  final DateTime joinDate;
  final double monthlyFee;
  final String? profilePic;
  final String? fcmToken;

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? map['id'] as String,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      batch: map['batch'] as String? ?? 'morning',
      beltRank: map['belt_rank'] as String? ?? 'white',
      joinDate: map['join_date'] != null
          ? DateTime.parse(map['join_date'] as String)
          : DateTime.now(),
      monthlyFee: (map['monthly_fee'] as num?)?.toDouble() ?? 0,
      profilePic: map['profile_pic'] as String?,
      fcmToken: map['fcm_token'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'batch': batch,
        'belt_rank': beltRank,
        'join_date': joinDate.toIso8601String(),
        'monthly_fee': monthlyFee,
        'profile_pic': profilePic,
        'fcm_token': fcmToken,
      };

  StudentModel copyWith({
    String? name,
    String? phone,
    String? batch,
    String? beltRank,
    double? monthlyFee,
    String? profilePic,
  }) {
    return StudentModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      batch: batch ?? this.batch,
      beltRank: beltRank ?? this.beltRank,
      joinDate: joinDate,
      monthlyFee: monthlyFee ?? this.monthlyFee,
      profilePic: profilePic ?? this.profilePic,
      fcmToken: fcmToken,
    );
  }

  /// Returns initials for avatar (max 2 chars).
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  List<Object?> get props => [id, userId, name, email, batch, beltRank];
}
