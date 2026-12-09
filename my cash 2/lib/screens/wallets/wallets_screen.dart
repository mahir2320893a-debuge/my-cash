import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../core/currency_formatters.dart';
import '../../models/wallet_model.dart';
import '../../providers/wallet_provider.dart';

class WalletsScreen extends StatefulWidget {
  const WalletsScreen({Key? key}) : super(key: key);

  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  void _showTransferDialog(BuildContext context, WalletProvider walletProvider) {
    if (walletProvider.wallets.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need at least 2 wallets to transfer funds.')),
      );
      return;
    }

    String fromWalletId = walletProvider.wallets[0].id;
    String toWalletId = walletProvider.wallets[1].id;
    final amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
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
              const Text(
                'Transfer Between Wallets',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              const Text('From Wallet', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: fromWalletId,
                items: walletProvider.wallets.map((w) {
                  return DropdownMenuItem(
                    value: w.id,
                    child: Text('${w.name} (${AppConstants.currencySymbol}${w.balance.toStringAsFixed(0)})'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setModalState(() => fromWalletId = val);
                },
              ),
              const SizedBox(height: 14),

              const Text('To Wallet', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: toWalletId,
                items: walletProvider.wallets.map((w) {
                  return DropdownMenuItem(
                    value: w.id,
                    child: Text('${w.name} (${AppConstants.currencySymbol}${w.balance.toStringAsFixed(0)})'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setModalState(() => toWalletId = val);
                },
              ),
              const SizedBox(height: 14),

              const Text('Amount to Transfer', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  prefixText: '${AppConstants.currencySymbol} ',
                  hintText: '500',
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                  if (fromWalletId == toWalletId) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Source and destination cannot be the same')),
                    );
                    return;
                  }
                  if (amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a valid transfer amount')),
                    );
                    return;
                  }

                  final success = walletProvider.transfer(
                    sourceWalletId: fromWalletId,
                    destinationWalletId: toWalletId,
                    amount: amount,
                  );

                  if (success) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Transferred ${AppConstants.currencySymbol}$amount successfully!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Insufficient balance in source wallet'),
                        backgroundColor: AppColors.expense,
                      ),
                    );
                  }
                },
                child: const Text('Complete Transfer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddWalletDialog(BuildContext context, WalletProvider walletProvider) {
    final nameController = TextEditingController();
    final balanceController = TextEditingController();
    WalletType selectedType = WalletType.cash;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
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
              const Text('Add New Wallet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('Wallet Name', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(hintText: 'e.g. Nagad, City Bank, Petty Cash'),
              ),
              const SizedBox(height: 14),
              const Text('Initial Balance', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: balanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixText: '${AppConstants.currencySymbol} ',
                  hintText: '0',
                ),
              ),
              const SizedBox(height: 14),
              const Text('Wallet Type', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              DropdownButtonFormField<WalletType>(
                value: selectedType,
                items: const [
                  DropdownMenuItem(value: WalletType.cash, child: Text('Cash Wallet')),
                  DropdownMenuItem(value: WalletType.bank, child: Text('Bank Account')),
                  DropdownMenuItem(value: WalletType.mobileWallet, child: Text('Mobile Financial Service (bKash / Nagad)')),
                ],
                onChanged: (val) {
                  if (val != null) setModalState(() => selectedType = val);
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final balance = double.tryParse(balanceController.text.trim()) ?? 0.0;
                  if (name.isEmpty) return;

                  final newWallet = WalletModel(
                    id: 'w_${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    type: selectedType,
                    balance: balance,
                    icon: selectedType == WalletType.cash
                        ? Icons.account_balance_wallet_rounded
                        : selectedType == WalletType.bank
                            ? Icons.account_balance_rounded
                            : Icons.phone_android_rounded,
                    color: selectedType == WalletType.mobileWallet
                        ? const Color(0xFFE26127)
                        : AppColors.primary,
                  );

                  walletProvider.addWallet(newWallet);
                  Navigator.pop(ctx);
                },
                child: const Text('Add Wallet'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = Provider.of<WalletProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Wallets & Accounts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.compare_arrows_rounded, color: AppColors.primary, size: 28),
            tooltip: 'Transfer Funds',
            onPressed: () => _showTransferDialog(context, walletProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Combined Balance',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        CurrencyFormatters.formatWithDecimals(walletProvider.totalBalance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () => _showTransferDialog(context, walletProvider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(100, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Text('Transfer', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Accounts',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                TextButton.icon(
                  onPressed: () => _showAddWalletDialog(context, walletProvider),
                  icon: const Icon(Icons.add, size: 18, color: AppColors.primary),
                  label: const Text('Add Account', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            ...walletProvider.wallets.map((wallet) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: wallet.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(wallet.icon, color: wallet.color, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            wallet.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            wallet.accountNumber ??
                                (wallet.type == WalletType.cash ? 'Physical Cash' : 'Digital Wallet'),
                            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatters.formatWhole(wallet.balance),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

