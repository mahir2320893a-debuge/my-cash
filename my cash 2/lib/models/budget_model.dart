class BudgetModel {
  final String id;
  final String categoryName;
  final double limitAmount;
  double spentAmount;
  final int month;
  final int year;

  BudgetModel({
    required this.id,
    required this.categoryName,
    required this.limitAmount,
    this.spentAmount = 0.0,
    required this.month,
    required this.year,
  });

  double get remainingAmount => (limitAmount - spentAmount) > 0 ? (limitAmount - spentAmount) : 0;
  double get progressPercentage => limitAmount > 0 ? (spentAmount / limitAmount).clamp(0.0, 1.0) : 0.0;
  bool get isNearLimit => progressPercentage >= 0.8 && !isOverLimit;
  bool get isOverLimit => spentAmount > limitAmount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryName': categoryName,
      'limitAmount': limitAmount,
      'spentAmount': spentAmount,
      'month': month,
      'year': year,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] ?? '',
      categoryName: map['categoryName'] ?? '',
      limitAmount: (map['limitAmount'] ?? 0.0).toDouble(),
      spentAmount: (map['spentAmount'] ?? 0.0).toDouble(),
      month: map['month'] ?? DateTime.now().month,
      year: map['year'] ?? DateTime.now().year,
    );
  }
}

