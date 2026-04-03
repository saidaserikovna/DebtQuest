import 'package:cloud_firestore/cloud_firestore.dart';

class GoalModel {
  final String id;
  final String userId;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime createdAt;
  final bool isCompleted;

  GoalModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    required this.createdAt,
    this.isCompleted = false,
  });

  double get progress => targetAmount > 0 ? (savedAmount / targetAmount).clamp(0, 1) : 0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'createdAt': Timestamp.fromDate(createdAt),
        'isCompleted': isCompleted,
      };

  factory GoalModel.fromMap(Map<String, dynamic> map) => GoalModel(
        id: map['id'] ?? '',
        userId: map['userId'] ?? '',
        title: map['title'] ?? '',
        targetAmount: (map['targetAmount'] ?? 0).toDouble(),
        savedAmount: (map['savedAmount'] ?? 0).toDouble(),
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        isCompleted: map['isCompleted'] ?? false,
      );
}
