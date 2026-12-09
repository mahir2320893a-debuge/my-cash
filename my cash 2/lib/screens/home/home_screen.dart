import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';
import '../../widgets/total_balance_card.dart';
import '../../widgets/quick_actions_row.dart';
import '../../widgets/transaction_tile.dart';
import '../transactions/add_transaction_screen.dart';
import '../transactions/all_transactions_screen.dart';
import '../budgets/budget_screen.dart';
import '../goals/savings_goals_screen.dart';
import '../reports/reports_screen.dart';
import '../wallets/wallets_screen.dart';
import '../qr/bangla_qr_screen.dart';
import '../assistant/ai_assistant_screen.dart';
import '../tools/split_bill_screen.dart';
import '../../services/account_storage_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  void _showActionModal(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon, {
    String? prefillPhone,
    double? prefillAmount,
  }) {
    final amountController = TextEditingController(
      text: prefillAmount != null && prefillAmount > 0
          ? prefillAmount.toStringAsFixed(0)
          : '',
    );
    final numberController = TextEditingController(text: prefillPhone ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primarySurface,
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (title == 'পেমেন্ট') ...[
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BanglaQrScreen(initialTab: 1)),
                  );
                },
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('বাংলা QR স্ক্যান করে পেমেন্ট করুন'),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: numberController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'প্রাপকের নম্বর / এজেন্ট নম্বর',
                hintText: '01XXXXXXXXX',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'পরিমাণ (৳)',
                hintText: '500',
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(amountController.text.trim()) ?? 0;
                final rawNumber = numberController.text.trim();
                var cleanNumber = rawNumber.replaceAll(RegExp(r'\D'), '');
                if (cleanNumber.startsWith('8801') && cleanNumber.length == 13) {
                  cleanNumber = cleanNumber.substring(2);
                }

                if (amt <= 0 || rawNumber.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('সঠিক নম্বর এবং পরিমাণ লিখুন')),
                  );
                  return;
                }
                if (cleanNumber.length != 11 ||
                    !RegExp(r'^01[3-9]\d{8}$').hasMatch(cleanNumber)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('সঠিক ১১-সংখ্যার মোবাইল নম্বর দিন (01XXXXXXXXX)')),
                  );
                  return;
                }

                final txProvider = Provider.of<TransactionProvider>(context, listen: false);
                final walletProvider = Provider.of<WalletProvider>(context, listen: false);
                final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);

                final isCashOut = title.contains('ক্যাশ আউট');
                final isSendMoney = title == 'সেন্ড মানি';
                final fee = isCashOut ? (amt * 0.01) : (isSendMoney && amt > 500 ? 5.0 : 0.0);
                final totalDeduct = amt + fee;

                if (walletProvider.totalBalance < totalDeduct) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('আপনার অ্যাকাউন্টে পর্যাপ্ত ব্যালেন্স নেই!'),
                      backgroundColor: AppColors.warning,
                    ),
                  );
                  return;
                }

                final serviceType = switch (title) {
                  'সেন্ড মানি' => BkashServiceType.sendMoney,
                  'ক্যাশ আউট' => BkashServiceType.cashOut,
                  'মোবাইল রিচার্জ' => BkashServiceType.mobileRecharge,
                  'পেমেন্ট' => BkashServiceType.payment,
                  'পে বিল' => BkashServiceType.payBill,
                  _ => BkashServiceType.general,
                };

                final newTx = TransactionModel(
                  id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
                  title: isCashOut ? 'ক্যাশ আউট (১% চার্জসহ)' : '$title ($rawNumber)',
                  amount: totalDeduct,
                  fee: fee,
                  type: TransactionType.expense,
                  serviceType: serviceType,
                  category: isCashOut ? 'ক্যাশ আউট' : 'অন্যান্য',
                  walletId: walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.id : 'w_main',
                  walletName: walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.name : 'My Cash Wallet',
                  date: DateTime.now(),
                  receiverOrSender: cleanNumber,
                );

                txProvider.addTransaction(
                  transaction: newTx,
                  walletProvider: walletProvider,
                  budgetProvider: budgetProvider,
                );

                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isCashOut
                      ? '🎉 ক্যাশ আউট সফল! পরিমাণ: ৳$amt, ১% ফি: ৳${fee.toStringAsFixed(2)}। TrxID: ${newTx.trxId}'
                      : '🎉 $title সফল হয়েছে! ৳$amt পাঠানো হয়েছে $rawNumber নম্বরে। TrxID: ${newTx.trxId}'),
                    backgroundColor: AppColors.income,
                    duration: const Duration(seconds: 4),
                  ),
                );
              },
              child: Text('$title নিশ্চিত করুন'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRequestMoneyModal(BuildContext context) {
    final phoneController = TextEditingController();
    final amountController = TextEditingController(text: '1000');
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primarySurface,
                  child: Icon(Icons.request_quote_rounded, color: AppColors.primary),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('টাকা রিকোয়েস্ট', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('বন্ধু বা পরিবারের কাছে টাকা অনুরোধ করুন', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'যার কাছে টাকা চাইছেন তার নম্বর',
                hintText: '01XXXXXXXXX',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'অনুরোধকৃত টাকার পরিমাণ (৳)',
                hintText: '1000',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'কারণ / নোট (ঐচ্ছিক)',
                hintText: 'যেমন: মেস ভাড়া বা টিউশন ফি',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                var digits = phoneController.text.replaceAll(RegExp(r'\D'), '');
                if (digits.startsWith('8801') && digits.length == 13) {
                  digits = digits.substring(2);
                }
                final amt = double.tryParse(amountController.text.trim()) ?? 0;

                if (digits.length != 11 || !RegExp(r'^01[3-9]\d{8}$').hasMatch(digits)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('সঠিক ১১-সংখ্যার মোবাইল নম্বর দিন')),
                  );
                  return;
                }

                final auth = Provider.of<AuthProvider>(context, listen: false);
                var myDigits = (auth.registeredPhone ?? '').replaceAll(RegExp(r'\D'), '');
                if (myDigits.startsWith('880')) myDigits = myDigits.substring(2);
                if (myDigits.isNotEmpty && digits == myDigits) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('নিজের নম্বরে মানি রিকোয়েস্ট পাঠানো যাবে না!')),
                  );
                  return;
                }

                if (amt <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('অনুরোধের সঠিক পরিমাণ লিখুন')),
                  );
                  return;
                }

                final txProvider = Provider.of<TransactionProvider>(context, listen: false);
                final walletProvider = Provider.of<WalletProvider>(context, listen: false);
                final auth = Provider.of<AuthProvider>(context, listen: false);
                final note = noteController.text.trim();
                final myPhone = AccountStorageService.cleanBdPhone(
                    auth.registeredPhone ?? '01712345678');

                final reqTx = TransactionModel(
                  id: 'tx_req_${DateTime.now().millisecondsSinceEpoch}',
                  title: 'টাকা রিকোয়েস্ট ($digits • ৳${amt.toStringAsFixed(0)})',
                  amount: 0,
                  fee: 0,
                  type: TransactionType.transfer,
                  category: 'অন্যান্য',
                  walletId: walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.id : 'w_main',
                  walletName: walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.name : 'My Cash Wallet',
                  date: DateTime.now(),
                  receiverOrSender: digits,
                  note: note.isEmpty ? 'টাকা রিকোয়েস্ট: ৳${amt.toStringAsFixed(0)}' : note,
                );

                txProvider.addTransaction(
                  transaction: reqTx,
                  walletProvider: walletProvider,
                );

                AccountStorageService.queueIncomingRequest(
                  toPhone: digits,
                  item: IncomingRequestItem(
                    from: myPhone,
                    amount: amt,
                    note: note.isEmpty ? 'টাকা রিকোয়েস্ট: ৳${amt.toStringAsFixed(0)}' : note,
                    trxId: reqTx.trxId,
                  ),
                );

                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('📩 $digits নম্বরে ৳${amt.toStringAsFixed(0)} এর মানি রিকোয়েস্ট পাঠানো হয়েছে! TrxID: ${reqTx.trxId}'),
                    backgroundColor: AppColors.income,
                    duration: const Duration(seconds: 4),
                  ),
                );
              },
              icon: const Icon(Icons.send_rounded),
              label: const Text('রিকোয়েস্ট পাঠান'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final wallet = Provider.of<WalletProvider>(context);
    final txProvider = Provider.of<TransactionProvider>(context);

    final userName = auth.currentUser?.name ?? 'Your Name';
    final recentTxs = txProvider.recentTransactions;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                          ),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('শুভ সকাল', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          Text(userName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryBorder, width: 1.2),
                          color: AppColors.primarySurface,
                        ),
                        child: IconButton(
                          tooltip: 'আমার বাংলা QR',
                          icon: const Icon(Icons.qr_code_2_rounded, color: AppColors.primary, size: 22),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const BanglaQrScreen(initialTab: 0)),
                            );
                          },
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.cardBorder, width: 1.2),
                          color: Colors.white,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary, size: 20),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('সব নোটিফিকেশন আপ-টু-ডেট আছে!')),
                            );
                          },
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              TotalBalanceCard(
                totalBalance: wallet.totalBalance,
                income: txProvider.totalIncome,
                expenses: txProvider.totalExpenses,
              ),
              const SizedBox(height: 12),
              if (txProvider.incomingRequests.isNotEmpty) ...[
                ...txProvider.incomingRequests.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final req = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF59E0B)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.notifications_active_rounded, color: Color(0xFFD97706)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'নতুন রিকোয়েস্ট (${req.from})',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                              ),
                              Text(
                                req.note,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF78350F)),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            txProvider.dismissIncomingRequest(idx);
                            _showActionModal(
                              context,
                              'সেন্ড মানি',
                              'রিকোয়েস্ট অনুযায়ী টাকা পাঠান',
                              Icons.send_rounded,
                              prefillPhone: req.from,
                              prefillAmount: req.amount,
                            );
                          },
                          child: const Text('পাঠান', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () => txProvider.dismissIncomingRequest(idx),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryDeep, AppColors.primary],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.smart_toy_rounded, color: Colors.white, size: 20),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'My Cash AI সহকারী • LIVE',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                            Text(
                              'খরচ, ব্যালেন্স ও সঞ্চয় নিয়ে প্রশ্ন করুন',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: Colors.white),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRequestMoneyModal(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        side: const BorderSide(color: AppColors.primary, width: 1.3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.request_quote_rounded, size: 17),
                      label: const Text('টাকা রিকোয়েস্ট', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SplitBillScreen()),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        side: const BorderSide(color: AppColors.primaryBorder, width: 1.3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.group_add_rounded, size: 17),
                      label: const Text('বিল স্প্লিট', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const BanglaQrScreen(initialTab: 1)),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 17),
                      label: const Text('বাংলা QR', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              QuickActionsRow(
                onSendMoneyTap: () => _showActionModal(context, 'সেন্ড মানি', 'অন্য My Cash নম্বরে টাকা পাঠান', Icons.send_rounded),
                onCashOutTap: () => _showActionModal(context, 'ক্যাশ আউট', 'এজেন্ট থেকে নগদ উত্তোলন করুন', Icons.atm_rounded),
                onRechargeTap: () => _showActionModal(context, 'মোবাইল রিচার্জ', 'যেকোনো প্রিপেইড/পোস্টপেইড রিচার্জ', Icons.phone_android_rounded),
                onPaymentTap: () => _showActionModal(context, 'পেমেন্ট', 'মার্চেন্ট পেমেন্ট সম্পন্ন করুন', Icons.storefront_rounded),
                onAddMoneyTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WalletsScreen()),
                  );
                },
                onPayBillTap: () => _showActionModal(context, 'পে বিল', 'বিদ্যুৎ, গ্যাস, ইন্টারনেট বিল দিন', Icons.receipt_long_rounded),
                onSavingsTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SavingsGoalsScreen()),
                  );
                },
                onBudgetTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BudgetScreen()),
                  );
                },
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'সাম্প্রতিক লেনদেন',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AllTransactionsScreen()),
                      );
                    },
                    child: const Text(
                      'সব দেখুন',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentTxs.length,
                itemBuilder: (context, index) {
                  final tx = recentTxs[index];
                  final category = txProvider.getCategoryByName(tx.category);
                  return TransactionTile(
                    transaction: tx,
                    category: category,
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        builder: (ctx) => Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tx.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text('TrxID: ${tx.trxId}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                              const Divider(height: 24),
                              Text('পরিমাণ: ৳${tx.amount}'),
                              if (tx.fee > 0) Text('চার্জ: ৳${tx.fee}'),
                              if (tx.receiverOrSender != null) Text('প্রাপক/প্রেরক: ${tx.receiverOrSender}'),
                              if (tx.note != null) Text('নোট: ${tx.note}'),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
