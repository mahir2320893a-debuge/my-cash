import 'package:flutter/material.dart';

class SavingsGoalModel {
  final String id;
  final String title;
  final double targetAmount;
  double currentAmount;
  final DateTime targetDate;
  final IconData icon;
  final Color color;
  final String? note;

  SavingsGoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.targetDate,
    required this.icon,
    required this.color,
    this.note,
  });

  double get progress => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
  bool get isCompleted => currentAmount >= targetAmount;
  double get remainingAmount => (targetAmount - currentAmount) > 0 ? (targetAmount - currentAmount) : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'targetDate': targetDate.toIso8601String(),
      'iconCode': icon.codePoint,
      'colorValue': color.value,
      'note': note,
    };
  }

  factory SavingsGoalModel.fromMap(Map<String, dynamic> map) {
    return SavingsGoalModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      targetAmount: (map['targetAmount'] ?? 0.0).toDouble(),
      currentAmount: (map['currentAmount'] ?? 0.0).toDouble(),
      targetDate: DateTime.tryParse(map['targetDate'] ?? '') ?? DateTime.now().add(const Duration(days: 90)),
      icon: IconData(map['iconCode'] ?? Icons.laptop_mac.codePoint, fontFamily: 'MaterialIcons'),
      color: Color(map['colorValue'] ?? 0xFF0F5944),
      note: map['note'],
    );
  }
}

