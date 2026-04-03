import 'package:cloud_firestore/cloud_firestore.dart';

class DebtModel {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final double paidAmount;
  final DateTime createdAt;
  final bool isPaid;

  DebtModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    this.paidAmount = 0,
    required this.createdAt,
    this.isPaid = false,
  });

  double get progress => amount > 0 ? (paidAmount / amount).clamp(0, 1) : 0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'amount': amount,
        'paidAmount': paidAmount,
        'createdAt': Timestamp.fromDate(createdAt),
        'isPaid': isPaid,
      };

  factory DebtModel.fromMap(Map<String, dynamic> map) => DebtModel(
        id: map['id'] ?? '',
        userId: map['userId'] ?? '',
        title: map['title'] ?? '',
        amount: (map['amount'] ?? 0).toDouble(),
        paidAmount: (map['paidAmount'] ?? 0).toDouble(),
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        isPaid: map['isPaid'] ?? false,
      );
}
