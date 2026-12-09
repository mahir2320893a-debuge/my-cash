import 'package:flutter/material.dart';
import '../models/budget_model.dart';
import '../services/mock_data_service.dart';

class BudgetProvider extends ChangeNotifier {
  List<BudgetModel> _budgets = [];

  List<BudgetModel> get budgets => _budgets;

  double get totalBudgetLimit => _budgets.fold(0.0, (sum, b) => sum + b.limitAmount);
  double get totalBudgetSpent => _budgets.fold(0.0, (sum, b) => sum + b.spentAmount);

  BudgetProvider() {
    _budgets = MockDataService.getInitialBudgets();
  }

  void recordExpense(String categoryName, double amount) {
    final index = _budgets.indexWhere((b) => b.categoryName.toLowerCase() == categoryName.toLowerCase());
    if (index != -1) {
      _budgets[index].spentAmount += amount;
      notifyListeners();
    }
  }

  void setOrUpdateBudget(String categoryName, double limitAmount) {
    final now = DateTime.now();
    final index = _budgets.indexWhere((b) => b.categoryName.toLowerCase() == categoryName.toLowerCase());
    if (index != -1) {
      _budgets[index] = BudgetModel(
        id: _budgets[index].id,
        categoryName: categoryName,
        limitAmount: limitAmount,
        spentAmount: _budgets[index].spentAmount,
        month: now.month,
        year: now.year,
      );
    } else {
      _budgets.add(
        BudgetModel(
          id: 'bg_${DateTime.now().millisecondsSinceEpoch}',
          categoryName: categoryName,
          limitAmount: limitAmount,
          spentAmount: 0.0,
          month: now.month,
          year: now.year,
        ),
      );
    }
    notifyListeners();
  }

  List<BudgetModel> get nearLimitBudgets {
    return _budgets.where((b) => b.isNearLimit || b.isOverLimit).toList();
  }
}

