import 'package:flutter/material.dart';

enum WalletType { cash, bank, mobileWallet }

class WalletModel {
  final String id;
  final String name;
  final WalletType type;
  double balance;
  final IconData icon;
  final Color color;
  final String? accountNumber;

  WalletModel({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.icon,
    required this.color,
    this.accountNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'balance': balance,
      'iconCode': icon.codePoint,
      'colorValue': color.value,
      'accountNumber': accountNumber,
    };
  }

  factory WalletModel.fromMap(Map<String, dynamic> map) {
    return WalletModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: WalletType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => WalletType.cash,
      ),
      balance: (map['balance'] ?? 0.0).toDouble(),
      icon: IconData(map['iconCode'] ?? Icons.account_balance_wallet.codePoint, fontFamily: 'MaterialIcons'),
      color: Color(map['colorValue'] ?? 0xFF0F5944),
      accountNumber: map['accountNumber'],
    );
  }
}

