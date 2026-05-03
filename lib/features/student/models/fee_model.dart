// lib/features/student/models/fee_model.dart
// DragonFist — Fee payment record model.

import 'package:equatable/equatable.dart';

class FeeModel extends Equatable {
  const FeeModel({
    required this.id,
    required this.studentId,
    required this.month,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.paidDate,
    this.method,
    this.receiptId,
  });

  final String id;
  final String studentId;
  final String month; // "YYYY-MM"
  final double amount;
  final DateTime dueDate;
  final String status; // "paid" | "pending" | "overdue"
  final DateTime? paidDate;
  final String? method; // "cash" | "upi" | "bank"
  final String? receiptId;

  bool get isPaid => status == 'paid';
  bool get isOverdue => status == 'overdue';
  bool get isPending => status == 'pending';

  factory FeeModel.fromMap(Map<String, dynamic> map) {
    return FeeModel(
      id: map['id'] as String,
      studentId: map['student_id'] as String,
      month: map['month'] as String,
      amount: (map['amount'] as num).toDouble(),
      dueDate: DateTime.parse(map['due_date'] as String),
      status: map['status'] as String? ?? 'pending',
      paidDate: map['paid_date'] != null
          ? DateTime.parse(map['paid_date'] as String)
          : null,
      method: map['method'] as String?,
      receiptId: map['receipt_id'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'student_id': studentId,
        'month': month,
        'amount': amount,
        'due_date': dueDate.toIso8601String().split('T')[0],
        'status': status,
        'paid_date': paidDate?.toIso8601String().split('T')[0],
        'method': method,
        'receipt_id': receiptId,
      };

  @override
  List<Object?> get props => [id, studentId, month, status];
}
