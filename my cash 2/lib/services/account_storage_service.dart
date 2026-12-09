import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';

class SavedAccountInfo {
  final String phone;
  final String name;
  final String pin;
  final String nid;

  const SavedAccountInfo({
    required this.phone,
    required this.name,
    required this.pin,
    required this.nid,
  });

  Map<String, dynamic> toMap() => {
        'phone': phone,
        'name': name,
        'pin': pin,
        'nid': nid,
      };

  factory SavedAccountInfo.fromMap(Map<String, dynamic> map) => SavedAccountInfo(
        phone: map['phone'] ?? '',
        name: map['name'] ?? 'My Cash User',
        pin: map['pin'] ?? '12345',
        nid: map['nid'] ?? '8291049281',
      );
}

class PendingTransferItem {
  final String from;
  final double amount;
  final String trxId;
  final String note;

  const PendingTransferItem({
    required this.from,
    required this.amount,
    required this.trxId,
    required this.note,
  });

  Map<String, dynamic> toMap() => {
        'from': from,
        'amount': amount,
        'trxId': trxId,
        'note': note,
      };

  factory PendingTransferItem.fromMap(Map<String, dynamic> map) =>
      PendingTransferItem(
        from: map['from'] ?? '',
        amount: (map['amount'] ?? 0).toDouble(),
        trxId: map['trxId'] ?? '',
        note: map['note'] ?? '',
      );
}

class IncomingRequestItem {
  final String from;
  final double amount;
  final String note;
  final String trxId;

  const IncomingRequestItem({
    required this.from,
    required this.amount,
    required this.note,
    required this.trxId,
  });

  Map<String, dynamic> toMap() => {
        'from': from,
        'amount': amount,
        'note': note,
        'trxId': trxId,
      };

  factory IncomingRequestItem.fromMap(Map<String, dynamic> map) =>
      IncomingRequestItem(
        from: map['from'] ?? '',
        amount: (map['amount'] ?? 0).toDouble(),
        note: map['note'] ?? '',
        trxId: map['trxId'] ?? '',
      );
}

class AccountStorageService {
  static const String _vaultKey = 'my_cash_accounts_vault';

  static String cleanBdPhone(String raw) {
    var num = raw.replaceAll(RegExp(r'\D'), '');
    if (num.startsWith('8801') && num.length == 13) {
      num = num.substring(2);
    }
    return num;
  }

  static bool isValidBdPhone(String raw) {
    final clean = cleanBdPhone(raw);
    return clean.length == 11 && RegExp(r'^01[3-9]\d{8}$').hasMatch(clean);
  }

  static String? detectOperator(String raw) {
    final clean = cleanBdPhone(raw);
    if (clean.length < 3) return null;
    final p3 = clean.substring(0, 3);
    if (p3 == '017' || p3 == '013') return 'Grameenphone';
    if (p3 == '018') return 'Robi';
    if (p3 == '019' || p3 == '014') return 'Banglalink';
    if (p3 == '016') return 'Airtel';
    if (p3 == '015') return 'Teletalk';
    return null;
  }

  static Future<void> saveAccountToVault(SavedAccountInfo info) async {
    final clean = cleanBdPhone(info.phone);
    if (!isValidBdPhone(clean)) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_vaultKey);
    final Map<String, dynamic> map =
        raw != null ? Map<String, dynamic>.from(jsonDecode(raw)) : {};
    map[clean] = SavedAccountInfo(
      phone: clean,
      name: info.name,
      pin: info.pin,
      nid: info.nid,
    ).toMap();
    await prefs.setString(_vaultKey, jsonEncode(map));
  }

  static Future<List<SavedAccountInfo>> getSavedAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_vaultKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final Map<String, dynamic> map = jsonDecode(raw);
      return map.values
          .map((v) => SavedAccountInfo.fromMap(Map<String, dynamic>.from(v)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveWalletsForPhone(
      String phone, List<WalletModel> wallets) async {
    final clean = cleanBdPhone(phone);
    if (clean.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'my_cash_wallets_$clean',
      jsonEncode(wallets.map((w) => w.toMap()).toList()),
    );
  }

  static Future<List<WalletModel>?> loadWalletsForPhone(String phone) async {
    final clean = cleanBdPhone(phone);
    if (clean.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('my_cash_wallets_$clean');
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => WalletModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveTransactionsForPhone(
      String phone, List<TransactionModel> txs) async {
    final clean = cleanBdPhone(phone);
    if (clean.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'my_cash_txs_$clean',
      jsonEncode(txs.map((t) => t.toMap()).toList()),
    );
  }

  static Future<List<TransactionModel>?> loadTransactionsForPhone(
      String phone) async {
    final clean = cleanBdPhone(phone);
    if (clean.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('my_cash_txs_$clean');
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => TransactionModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  static Future<void> queuePendingTransfer({
    required String toPhone,
    required PendingTransferItem item,
  }) async {
    final clean = cleanBdPhone(toPhone);
    if (!isValidBdPhone(clean)) return;
    final prefs = await SharedPreferences.getInstance();
    final key = 'my_cash_pending_tx_$clean';
    final raw = prefs.getString(key);
    final List<dynamic> list = raw != null ? jsonDecode(raw) : [];
    list.insert(0, item.toMap());
    await prefs.setString(key, jsonEncode(list));
  }

  static Future<List<PendingTransferItem>> takePendingTransfers(
      String phone) async {
    final clean = cleanBdPhone(phone);
    if (clean.isEmpty) return [];
    final prefs = await SharedPreferences.getInstance();
    final key = 'my_cash_pending_tx_$clean';
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    await prefs.remove(key);
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => PendingTransferItem.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> queueIncomingRequest({
    required String toPhone,
    required IncomingRequestItem item,
  }) async {
    final clean = cleanBdPhone(toPhone);
    if (!isValidBdPhone(clean)) return;
    final prefs = await SharedPreferences.getInstance();
    final key = 'my_cash_reqs_$clean';
    final raw = prefs.getString(key);
    final List<dynamic> list = raw != null ? jsonDecode(raw) : [];
    list.insert(0, item.toMap());
    await prefs.setString(key, jsonEncode(list));
  }

  static Future<List<IncomingRequestItem>> loadIncomingRequests(
      String phone) async {
    final clean = cleanBdPhone(phone);
    if (clean.isEmpty) return [];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('my_cash_reqs_$clean');
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => IncomingRequestItem.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveIncomingRequests(
      String phone, List<IncomingRequestItem> items) async {
    final clean = cleanBdPhone(phone);
    if (clean.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'my_cash_reqs_$clean',
      jsonEncode(items.map((e) => e.toMap()).toList()),
    );
  }
}
