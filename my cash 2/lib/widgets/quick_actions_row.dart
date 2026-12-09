import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class QuickActionsRow extends StatelessWidget {
  final VoidCallback onSendMoneyTap;
  final VoidCallback onCashOutTap;
  final VoidCallback onRechargeTap;
  final VoidCallback onPaymentTap;
  final VoidCallback onAddMoneyTap;
  final VoidCallback onPayBillTap;
  final VoidCallback onSavingsTap;
  final VoidCallback onBudgetTap;

  const QuickActionsRow({
    Key? key,
    required this.onSendMoneyTap,
    required this.onCashOutTap,
    required this.onRechargeTap,
    required this.onPaymentTap,
    required this.onAddMoneyTap,
    required this.onPayBillTap,
    required this.onSavingsTap,
    required this.onBudgetTap,
  }) : super(key: key);

  Widget _buildItem(IconData icon, String label, VoidCallback onTap, {Color? iconColor}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: iconColor ?? AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildItem(Icons.send_rounded, 'সেন্ড মানি', onSendMoneyTap),
              _buildItem(Icons.atm_rounded, 'ক্যাশ আউট', onCashOutTap),
              _buildItem(Icons.phone_android_rounded, 'মোবাইল রিচার্জ', onRechargeTap),
              _buildItem(Icons.storefront_rounded, 'পেমেন্ট', onPaymentTap),
            ],
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildItem(Icons.add_card_rounded, 'অ্যাড মানি', onAddMoneyTap),
              _buildItem(Icons.receipt_long_rounded, 'পে বিল', onPayBillTap),
              _buildItem(Icons.savings_rounded, 'সেভিংস', onSavingsTap),
              _buildItem(Icons.pie_chart_rounded, 'বাজেট প্ল্যানার', onBudgetTap),
            ],
          ),
        ],
      ),
    );
  }
}
