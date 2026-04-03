import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String id;
  final String userId;
  final double amount;
  final String category;
  final String type; // 'necessary' or 'unnecessary'
  final DateTime date;
  final String? note;

  ExpenseModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
    this.note,
  });

  bool get isUnnecessary => type == 'unnecessary';

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'amount': amount,
        'category': category,
        'type': type,
        'date': Timestamp.fromDate(date),
        'note': note,
      };

  factory ExpenseModel.fromMap(Map<String, dynamic> map) => ExpenseModel(
        id: map['id'] ?? '',
        userId: map['userId'] ?? '',
        amount: (map['amount'] ?? 0).toDouble(),
        category: map['category'] ?? '',
        type: map['type'] ?? 'necessary',
        date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
        note: map['note'],
      );
}
