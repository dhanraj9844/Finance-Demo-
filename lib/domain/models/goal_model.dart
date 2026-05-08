import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class GoalModel extends Equatable {
  final String id;
  final String title;
  final String type; // 'savings' or 'budget'
  final double targetAmount;
  final double currentAmount;
  final DateTime deadline;
  final bool isCompleted;
  final int streakDays;
  final DateTime createdAt;

  const GoalModel({
    required this.id,
    required this.title,
    required this.type,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
    required this.isCompleted,
    required this.streakDays,
    required this.createdAt,
  });

  // Progress percentage 0.0 to 1.0
  double get progress {
    if (targetAmount == 0) return 0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  // Remaining amount
  double get remaining =>
      (targetAmount - currentAmount).clamp(0, double.infinity);

  // Days left until deadline
  int get daysLeft => deadline.difference(DateTime.now()).inDays;

  factory GoalModel.fromMap(Map<String, dynamic> map, String docId) {
    return GoalModel(
      id: docId,
      title: map['title'] as String,
      type: map['type'] as String,
      targetAmount: (map['targetAmount'] as num).toDouble(),
      currentAmount: (map['currentAmount'] as num).toDouble(),
      deadline: (map['deadline'] as Timestamp).toDate(),
      isCompleted: map['isCompleted'] as bool? ?? false,
      streakDays: map['streakDays'] as int? ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'deadline': Timestamp.fromDate(deadline),
      'isCompleted': isCompleted,
      'streakDays': streakDays,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  GoalModel copyWith({
    String? id,
    String? title,
    String? type,
    double? targetAmount,
    double? currentAmount,
    DateTime? deadline,
    bool? isCompleted,
    int? streakDays,
    DateTime? createdAt,
  }) {
    return GoalModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
      streakDays: streakDays ?? this.streakDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, title, type, targetAmount, currentAmount];
}
