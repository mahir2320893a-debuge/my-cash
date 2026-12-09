import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../services/account_storage_service.dart';
import '../services/mock_data_service.dart';
import 'wallet_provider.dart';
import 'budget_provider.dart';

class TransactionProvider extends ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];
  List<IncomingRequestItem> _incomingRequests = [];
  String _activePhone = '';

  List<TransactionModel> get transactions => _transactions;
  List<CategoryModel> get categories => _categories;
  List<IncomingRequestItem> get incomingRequests => _incomingRequests;

  List<TransactionModel> get recentTransactions {
    final list = List<TransactionModel>.from(_transactions);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list.take(5).toList();
  }

  TransactionProvider() {
    _transactions = MockDataService.getInitialTransactions();
    _categories = MockDataService.getInitialCategories();
  }

  Future<int> loadForPhone(String phone, WalletProvider walletProvider) async {
    final clean = AccountStorageService.cleanBdPhone(phone);
    _activePhone = clean;
    final stored = await AccountStorageService.loadTransactionsForPhone(clean);
    if (stored != null) {
      _transactions = stored;
    } else {
      _transactions = MockDataService.getInitialTransactions();
      await AccountStorageService.saveTransactionsForPhone(clean, _transactions);
    }
    _incomingRequests = await AccountStorageService.loadIncomingRequests(clean);
    final receivedCount = await receivePendingForPhone(clean, walletProvider);
    notifyListeners();
    return receivedCount;
  }

  Future<void> resetForPhone(String phone, WalletProvider walletProvider) async {
    final clean = AccountStorageService.cleanBdPhone(phone);
    _activePhone = clean;
    _transactions = MockDataService.getInitialTransactions();
    await AccountStorageService.saveTransactionsForPhone(clean, _transactions);
    _incomingRequests = await AccountStorageService.loadIncomingRequests(clean);
    await receivePendingForPhone(clean, walletProvider);
    notifyListeners();
  }

  Future<int> receivePendingForPhone(
      String phone, WalletProvider walletProvider) async {
    final clean = AccountStorageService.cleanBdPhone(phone);
    if (clean.isEmpty) return 0;
    final pending = await AccountStorageService.takePendingTransfers(clean);
    int added = 0;
    final mainWalletId =
        walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.id : 'w_main';
    final mainWalletName = walletProvider.wallets.isNotEmpty
        ? walletProvider.wallets.first.name
        : 'My Cash Wallet';

    for (final item in pending) {
      if (item.amount <= 0) continue;
      if (_transactions.any((t) => t.trxId == item.trxId)) continue;
      final tx = TransactionModel(
        id: 'tx_in_${DateTime.now().millisecondsSinceEpoch}_$added',
        title: 'টাকা গ্রহণ (${item.from} থেকে)',
        amount: item.amount,
        fee: 0,
        type: TransactionType.income,
        serviceType: BkashServiceType.addMoney,
        category: 'বেতন ও ইনকাম',
        walletId: mainWalletId,
        walletName: mainWalletName,
        date: DateTime.now(),
        receiverOrSender: item.from,
        note: item.note,
        trxId: item.trxId,
      );
      _transactions.insert(0, tx);
      walletProvider.adjustWalletBalance(mainWalletId, item.amount, true);
      added++;
    }

    _incomingRequests = await AccountStorageService.loadIncomingRequests(clean);
    if (added > 0) {
      await _persist();
    }
    notifyListeners();
    return added;
  }

  Future<void> dismissIncomingRequest(int index) async {
    if (index < 0 || index >= _incomingRequests.length) return;
    _incomingRequests.removeAt(index);
    if (_activePhone.isNotEmpty) {
      await AccountStorageService.saveIncomingRequests(
          _activePhone, _incomingRequests);
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    if (_activePhone.isNotEmpty) {
      await AccountStorageService.saveTransactionsForPhone(
          _activePhone, _transactions);
    }
  }

  double get totalIncome {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpenses {
    return _transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  void addTransaction({
    required TransactionModel transaction,
    required WalletProvider walletProvider,
    BudgetProvider? budgetProvider,
  }) {
    _transactions.insert(0, transaction);
    if (transaction.amount > 0) {
      walletProvider.adjustWalletBalance(
        transaction.walletId,
        transaction.amount,
        transaction.isIncome,
      );
    }

    if (transaction.isExpense && budgetProvider != null) {
      budgetProvider.recordExpense(transaction.category, transaction.amount);
    }

    if ((transaction.serviceType == BkashServiceType.sendMoney ||
            transaction.serviceType == BkashServiceType.payment) &&
        transaction.receiverOrSender != null &&
        AccountStorageService.isValidBdPhone(transaction.receiverOrSender!) &&
        _activePhone.isNotEmpty &&
        AccountStorageService.cleanBdPhone(transaction.receiverOrSender!) !=
            _activePhone) {
      final netAmount = (transaction.amount - transaction.fee).clamp(0.0, transaction.amount);
      if (netAmount > 0) {
        AccountStorageService.queuePendingTransfer(
          toPhone: transaction.receiverOrSender!,
          item: PendingTransferItem(
            from: _activePhone,
            amount: netAmount,
            trxId: transaction.trxId,
            note: transaction.note ?? transaction.title,
          ),
        );
      }
    }

    _persist();
    notifyListeners();
  }

  void deleteTransaction({
    required String transactionId,
    required WalletProvider walletProvider,
  }) {
    final index = _transactions.indexWhere((t) => t.id == transactionId);
    if (index != -1) {
      final tx = _transactions[index];
      if (tx.amount > 0) {
        walletProvider.adjustWalletBalance(
          tx.walletId,
          tx.amount,
          !tx.isIncome,
        );
      }
      _transactions.removeAt(index);
      _persist();
      notifyListeners();
    }
  }

  CategoryModel getCategoryByName(String name) {
    return _categories.firstWhere(
      (c) => c.name.toLowerCase() == name.toLowerCase(),
      orElse: () => _categories.first,
    );
  }
}

