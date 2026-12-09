import 'package:flutter/material.dart';
import '../models/wallet_model.dart';
import '../services/account_storage_service.dart';
import '../services/mock_data_service.dart';

class WalletProvider extends ChangeNotifier {
  List<WalletModel> _wallets = [];
  String _activePhone = '';

  List<WalletModel> get wallets => _wallets;

  double get totalBalance {
    return _wallets.fold(0.0, (sum, wallet) => sum + wallet.balance);
  }

  WalletProvider() {
    _wallets = MockDataService.getInitialWallets();
  }

  Future<void> loadForPhone(String phone) async {
    final clean = AccountStorageService.cleanBdPhone(phone);
    _activePhone = clean;
    final stored = await AccountStorageService.loadWalletsForPhone(clean);
    if (stored != null && stored.isNotEmpty) {
      _wallets = stored;
    } else {
      _wallets = MockDataService.getInitialWallets();
      await AccountStorageService.saveWalletsForPhone(clean, _wallets);
    }
    notifyListeners();
  }

  Future<void> resetForPhone(String phone) async {
    final clean = AccountStorageService.cleanBdPhone(phone);
    _activePhone = clean;
    _wallets = MockDataService.getInitialWallets();
    await AccountStorageService.saveWalletsForPhone(clean, _wallets);
    notifyListeners();
  }

  void _persist() {
    if (_activePhone.isNotEmpty) {
      AccountStorageService.saveWalletsForPhone(_activePhone, _wallets);
    }
  }

  WalletModel? getWalletById(String id) {
    try {
      return _wallets.firstWhere((w) => w.id == id);
    } catch (_) {
      return _wallets.isNotEmpty ? _wallets.first : null;
    }
  }

  void addWallet(WalletModel wallet) {
    _wallets.add(wallet);
    _persist();
    notifyListeners();
  }

  void updateWallet(WalletModel wallet) {
    final index = _wallets.indexWhere((w) => w.id == wallet.id);
    if (index != -1) {
      _wallets[index] = wallet;
      _persist();
      notifyListeners();
    }
  }

  void adjustWalletBalance(String walletId, double amount, bool isIncome) {
    final index = _wallets.indexWhere((w) => w.id == walletId);
    if (index != -1) {
      if (isIncome) {
        _wallets[index].balance += amount;
      } else {
        _wallets[index].balance -= amount;
      }
      _persist();
      notifyListeners();
    }
  }

  bool transfer({
    required String sourceWalletId,
    required String destinationWalletId,
    required double amount,
  }) {
    if (amount <= 0) return false;
    final sourceIndex = _wallets.indexWhere((w) => w.id == sourceWalletId);
    final destIndex = _wallets.indexWhere((w) => w.id == destinationWalletId);

    if (sourceIndex != -1 && destIndex != -1) {
      if (_wallets[sourceIndex].balance >= amount) {
        _wallets[sourceIndex].balance -= amount;
        _wallets[destIndex].balance += amount;
        _persist();
        notifyListeners();
        return true;
      }
    }
    return false;
  }
}

