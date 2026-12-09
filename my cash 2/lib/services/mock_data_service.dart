import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_constants.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';
import '../models/user_model.dart';

class MockDataService {
  static UserModel getInitialUser() {
    return UserModel(
      id: 'usr_001',
      name: 'Your Name',
      email: '01712-345678',
      biometricEnabled: true,
      currency: AppConstants.currencySymbol,
    );
  }

  static List<CategoryModel> getInitialCategories() {
    return [
      const CategoryModel(
        id: 'cat_send_money',
        name: 'সেন্ড মানি',
        icon: Icons.send_rounded,
        iconColor: AppColors.primary,
        bgColor: AppColors.primarySurface,
        isExpense: true,
      ),
      const CategoryModel(
        id: 'cat_cash_out',
        name: 'ক্যাশ আউট',
        icon: Icons.atm_rounded,
        iconColor: Color(0xFFC70C5B),
        bgColor: AppColors.primarySurface,
        isExpense: true,
      ),
      const CategoryModel(
        id: 'cat_recharge',
        name: 'মোবাইল রিচার্জ',
        icon: Icons.phone_android_rounded,
        iconColor: Color(0xFF2563EB),
        bgColor: Color(0xFFDBEAFE),
        isExpense: true,
      ),
      const CategoryModel(
        id: 'cat_payment',
        name: 'পেমেন্ট',
        icon: Icons.storefront_rounded,
        iconColor: Color(0xFFD97706),
        bgColor: Color(0xFFFEF3C7),
        isExpense: true,
      ),
      const CategoryModel(
        id: 'cat_add_money',
        name: 'অ্যাড মানি',
        icon: Icons.add_card_rounded,
        iconColor: Color(0xFF059669),
        bgColor: Color(0xFFD1FAE5),
        isExpense: false,
      ),
      const CategoryModel(
        id: 'cat_pay_bill',
        name: 'পে বিল',
        icon: Icons.receipt_long_rounded,
        iconColor: Color(0xFFE11D48),
        bgColor: Color(0xFFFFE4E6),
        isExpense: true,
      ),
    ];
  }

  static List<WalletModel> getInitialWallets() {
    return [
      WalletModel(
        id: 'w_mycash',
        name: 'My Cash অ্যাকাউন্ট',
        type: WalletType.mobileWallet,
        balance: 24850.0,
        icon: Icons.account_balance_wallet_rounded,
        color: AppColors.primary,
        accountNumber: '01712-345678',
      ),
      WalletModel(
        id: 'w_cash',
        name: 'ক্যাশ ইন হ্যান্ড',
        type: WalletType.cash,
        balance: 5200.0,
        icon: Icons.money_rounded,
        color: const Color(0xFF10B981),
      ),
      WalletModel(
        id: 'w_bank',
        name: 'লিংকড ব্যাংক (BRAC Bank)',
        type: WalletType.bank,
        balance: 35000.0,
        icon: Icons.account_balance_rounded,
        color: const Color(0xFF1E3A8A),
        accountNumber: '**** 8492',
      ),
    ];
  }

  static List<TransactionModel> getInitialTransactions() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 13, 15);
    final todayMorning = DateTime(now.year, now.month, now.day, 9, 30);
    final yesterday = DateTime(now.year, now.month, now.day - 1, 16, 45);
    final threeDaysAgo = DateTime(now.year, now.month, now.day - 3, 11, 00);

    return [
      TransactionModel(
        id: 'tx_1',
        title: 'Send Money to 01911-234567',
        amount: 1500.0,
        fee: 0.0,
        type: TransactionType.expense,
        serviceType: BkashServiceType.sendMoney,
        category: 'সেন্ড মানি',
        walletId: 'w_mycash',
        walletName: 'My Cash',
        date: today,
        receiverOrSender: '01911-234567 (Kamrul)',
        note: 'হস্টেল মেস ফি পরিশোধ',
        trxId: '9J73KL81',
      ),
      TransactionModel(
        id: 'tx_2',
        title: 'Mobile Recharge (Grameenphone)',
        amount: 100.0,
        fee: 0.0,
        type: TransactionType.expense,
        serviceType: BkashServiceType.mobileRecharge,
        category: 'মোবাইল রিচার্জ',
        walletId: 'w_mycash',
        walletName: 'My Cash',
        date: todayMorning,
        receiverOrSender: '01712-345678 (Self)',
        note: 'ইন্টারনেট ডাটা প্যাক',
        trxId: '9J62HQ19',
      ),
      TransactionModel(
        id: 'tx_3',
        title: 'Cash Out from Agent',
        amount: 2000.0,
        fee: 37.0,
        type: TransactionType.expense,
        serviceType: BkashServiceType.cashOut,
        category: 'ক্যাশ আউট',
        walletId: 'w_mycash',
        walletName: 'My Cash',
        date: yesterday,
        receiverOrSender: 'Agent 01822-998877 (Mayer Doa Store)',
        note: 'জরুরি নগদ ক্যাশ উত্তোলন',
        trxId: '9J51BB73',
      ),
      TransactionModel(
        id: 'tx_4',
        title: 'Add Money from Bank',
        amount: 10000.0,
        fee: 0.0,
        type: TransactionType.income,
        serviceType: BkashServiceType.addMoney,
        category: 'অ্যাড মানি',
        walletId: 'w_mycash',
        walletName: 'My Cash',
        date: threeDaysAgo,
        receiverOrSender: 'BRAC Bank A/C ****8492',
        note: 'মাসিক হাতখরচ ডিপোজিট',
        trxId: '9J18MA90',
      ),
      TransactionModel(
        id: 'tx_5',
        title: 'Payment at Shwapno Superstore',
        amount: 1450.0,
        fee: 0.0,
        type: TransactionType.expense,
        serviceType: BkashServiceType.payment,
        category: 'পেমেন্ট',
        walletId: 'w_mycash',
        walletName: 'My Cash',
        date: DateTime(now.year, now.month, now.day - 4),
        receiverOrSender: 'Merchant: Shwapno Dhanmondi 27',
        note: 'গ্রোসারি কেনাকাটা',
        trxId: '9J05XP44',
      ),
    ];
  }

  static List<BudgetModel> getInitialBudgets() {
    final now = DateTime.now();
    return [
      BudgetModel(
        id: 'bg_food',
        categoryName: 'খাবার ও ডাইনিং',
        limitAmount: 5000.0,
        spentAmount: 3800.0,
        month: now.month,
        year: now.year,
      ),
      BudgetModel(
        id: 'bg_send_money',
        categoryName: 'সেন্ড মানি ও ট্রান্সফার',
        limitAmount: 10000.0,
        spentAmount: 4500.0,
        month: now.month,
        year: now.year,
      ),
      BudgetModel(
        id: 'bg_bills',
        categoryName: 'ইউটিলিটি ও বিল পে',
        limitAmount: 3000.0,
        spentAmount: 1200.0,
        month: now.month,
        year: now.year,
      ),
    ];
  }

  static List<SavingsGoalModel> getInitialGoals() {
    final now = DateTime.now();
    return [
      SavingsGoalModel(
        id: 'sg_laptop',
        title: 'নতুন ল্যাপটপ',
        targetAmount: 85000.0,
        currentAmount: 35000.0,
        targetDate: DateTime(now.year, now.month + 3, 20),
        icon: Icons.laptop_mac_rounded,
        color: AppColors.primary,
        note: 'প্রোগ্রামিং শেখার জন্য ম্যাকবুক সেভিংস',
      ),
      SavingsGoalModel(
        id: 'sg_emergency',
        title: 'জরুরি ইমার্জেন্সি ফান্ড',
        targetAmount: 50000.0,
        currentAmount: 20000.0,
        targetDate: DateTime(now.year, now.month + 6, 1),
        icon: Icons.shield_rounded,
        color: const Color(0xFF2563EB),
        note: '৩ মাসের জরুরি ব্যাকআপ ফান্ড',
      ),
    ];
  }
}
