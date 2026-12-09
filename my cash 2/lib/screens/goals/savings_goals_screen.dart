import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../core/currency_formatters.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/savings_goal_provider.dart';
import '../../providers/wallet_provider.dart';

class SavingsGoalsScreen extends StatelessWidget {
  const SavingsGoalsScreen({Key? key}) : super(key: key);

  void _showAddContributionDialog(
    BuildContext context,
    SavingsGoalModel goal,
    SavingsGoalProvider goalProvider,
    WalletProvider walletProvider,
  ) {
    final amountController = TextEditingController();
    String selectedWalletId = walletProvider.wallets.first.id;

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
              Text(
                'Add to "${goal.title}"',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('Source Wallet', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: selectedWalletId,
                items: walletProvider.wallets.map((w) {
                  return DropdownMenuItem(
                    value: w.id,
                    child: Text('${w.name} (${AppConstants.currencySymbol}${w.balance.toStringAsFixed(0)})'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setModalState(() => selectedWalletId = val);
                },
              ),
              const SizedBox(height: 14),
              const Text('Amount to Save', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixText: '${AppConstants.currencySymbol} ',
                  hintText: '1000',
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                  final wallet = walletProvider.getWalletById(selectedWalletId);

                  if (amount <= 0) return;
                  if (wallet != null && wallet.balance < amount) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Not enough balance in this wallet')),
                    );
                    return;
                  }

                  goalProvider.contributeToGoal(
                    goalId: goal.id,
                    amount: amount,
                    walletProvider: walletProvider,
                    walletId: selectedWalletId,
                  );

                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added ৳$amount to "${goal.title}"!'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                child: const Text('Add Savings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNewGoalDialog(BuildContext context, SavingsGoalProvider goalProvider) {
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    final initialController = TextEditingController();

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
            const Text('New Savings Goal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('Goal Title', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: 'e.g. New Phone, Vacation, Bike'),
            ),
            const SizedBox(height: 14),
            const Text('Target Amount', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: '${AppConstants.currencySymbol} ',
                hintText: '50000',
              ),
            ),
            const SizedBox(height: 14),
            const Text('Already Saved (Optional)', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: initialController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: '${AppConstants.currencySymbol} ',
                hintText: '0',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                final target = double.tryParse(targetController.text.trim()) ?? 0.0;
                final initial = double.tryParse(initialController.text.trim()) ?? 0.0;

                if (title.isNotEmpty && target > 0) {
                  goalProvider.addGoal(
                    SavingsGoalModel(
                      id: 'sg_${DateTime.now().millisecondsSinceEpoch}',
                      title: title,
                      targetAmount: target,
                      currentAmount: initial,
                      targetDate: DateTime.now().add(const Duration(days: 90)),
                      icon: Icons.savings_rounded,
                      color: AppColors.primary,
                    ),
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Create Goal'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalProvider = Provider.of<SavingsGoalProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Savings Goals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 28),
            onPressed: () => _showNewGoalDialog(context, goalProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Targets',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                TextButton.icon(
                  onPressed: () => _showNewGoalDialog(context, goalProvider),
                  icon: const Icon(Icons.add, size: 18, color: AppColors.primary),
                  label: const Text('New Target', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            ...goalProvider.goals.map((goal) {
              final pct = (goal.progress * 100).toInt();

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: goal.color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(goal.icon, color: goal.color, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                goal.title,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${CurrencyFormatters.formatWhole(goal.currentAmount)} of ${CurrencyFormatters.formatWhole(goal.targetAmount)}',
                                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.actionAddBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$pct%',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: goal.progress,
                        minHeight: 10,
                        backgroundColor: AppColors.cardBorder.withOpacity(0.5),
                        valueColor: AlwaysStoppedAnimation<Color>(goal.color),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Remaining: ${CurrencyFormatters.formatWhole(goal.remainingAmount)}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _showAddContributionDialog(context, goal, goalProvider, walletProvider),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add Money'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(110, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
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

