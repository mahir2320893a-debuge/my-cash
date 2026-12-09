import 'package:flutter/material.dart';
import '../models/savings_goal_model.dart';
import '../services/mock_data_service.dart';
import 'wallet_provider.dart';

class SavingsGoalProvider extends ChangeNotifier {
  List<SavingsGoalModel> _goals = [];

  List<SavingsGoalModel> get goals => _goals;

  SavingsGoalProvider() {
    _goals = MockDataService.getInitialGoals();
  }

  void addGoal(SavingsGoalModel goal) {
    _goals.add(goal);
    notifyListeners();
  }

  void contributeToGoal({
    required String goalId,
    required double amount,
    required WalletProvider walletProvider,
    required String walletId,
  }) {
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index != -1 && amount > 0) {
      _goals[index].currentAmount += amount;
      walletProvider.adjustWalletBalance(walletId, amount, false);
      notifyListeners();
    }
  }

  void deleteGoal(String goalId) {
    _goals.removeWhere((g) => g.id == goalId);
    notifyListeners();
  }
}

