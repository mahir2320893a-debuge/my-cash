enum TransactionType { income, expense, transfer }

enum BkashServiceType {
  sendMoney,
  cashOut,
  mobileRecharge,
  payment,
  addMoney,
  payBill,
  savings,
  general
}

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final double fee;
  final TransactionType type;
  final BkashServiceType serviceType;
  final String category;
  final String walletId;
  final String walletName;
  final DateTime date;
  final String? note;
  final String? paymentMethod;
  final String? receiverOrSender;
  final String trxId;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    this.fee = 0.0,
    required this.type,
    this.serviceType = BkashServiceType.general,
    required this.category,
    required this.walletId,
    required this.walletName,
    required this.date,
    this.note,
    this.paymentMethod,
    this.receiverOrSender,
    String? trxId,
  }) : trxId = trxId ?? _generateTrxId();

  static String _generateTrxId() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final now = DateTime.now().millisecondsSinceEpoch.toString();
    final suffix = now.substring(now.length - 6);
    return '9J$suffix';
  }

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;
  bool get isTransfer => type == TransactionType.transfer;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'fee': fee,
      'type': type.name,
      'serviceType': serviceType.name,
      'category': category,
      'walletId': walletId,
      'walletName': walletName,
      'date': date.toIso8601String(),
      'note': note,
      'paymentMethod': paymentMethod,
      'receiverOrSender': receiverOrSender,
      'trxId': trxId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      fee: (map['fee'] ?? 0.0).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => TransactionType.expense,
      ),
      serviceType: BkashServiceType.values.firstWhere(
        (e) => e.name == map['serviceType'],
        orElse: () => BkashServiceType.general,
      ),
      category: map['category'] ?? 'General',
      walletId: map['walletId'] ?? 'w_bkash',
      walletName: map['walletName'] ?? 'My Cash',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      note: map['note'],
      paymentMethod: map['paymentMethod'],
      receiverOrSender: map['receiverOrSender'],
      trxId: map['trxId'],
    );
  }
}
