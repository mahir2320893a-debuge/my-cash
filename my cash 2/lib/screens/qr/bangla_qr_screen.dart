import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/bangla_qr.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/bangla_qr_view.dart';

class BanglaQrScreen extends StatefulWidget {
  final int initialTab;

  const BanglaQrScreen({Key? key, this.initialTab = 0}) : super(key: key);

  @override
  State<BanglaQrScreen> createState() => _BanglaQrScreenState();
}

class _BanglaQrScreenState extends State<BanglaQrScreen>
    with SingleTickerProviderStateMixin {
  late int _selectedTab;
  late AnimationController _scanAnimController;
  final TextEditingController _dynamicAmountController = TextEditingController();
  final TextEditingController _pasteQrController = TextEditingController();
  double _dynamicAmount = 0;

  static const List<Map<String, dynamic>> _demoMerchants = [
    {
      'name': 'Shwapno Super Shop',
      'bnName': 'স্বপ্ন সুপার শপ',
      'phone': '01711223344',
      'type': 'MERCHANT',
      'amount': 850.0,
      'city': 'Dhaka',
      'icon': Icons.shopping_cart_rounded,
    },
    {
      'name': 'Pathao Food',
      'bnName': 'পাঠাও ফুড',
      'phone': '01819445566',
      'type': 'MERCHANT',
      'amount': 0.0,
      'city': 'Dhaka',
      'icon': Icons.fastfood_rounded,
    },
    {
      'name': 'Aarong Lifestyle',
      'bnName': 'আড়ং লাইফস্টাইল',
      'phone': '01911778899',
      'type': 'MERCHANT',
      'amount': 1500.0,
      'city': 'Dhaka',
      'icon': Icons.storefront_rounded,
    },
    {
      'name': 'My Cash Agent Point',
      'bnName': 'মাই ক্যাশ এজেন্ট',
      'phone': '01612334455',
      'type': 'AGENT',
      'amount': 0.0,
      'city': 'Chattogram',
      'icon': Icons.atm_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _scanAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanAnimController.dispose();
    _dynamicAmountController.dispose();
    _pasteQrController.dispose();
    super.dispose();
  }

  void _handleScannedRaw(String raw) {
    final parsed = BanglaQrPayload.parse(raw);
    if (parsed == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('সঠিক বাংলা QR কোড বা ১১ সংখ্যার নম্বর দিন'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    _showPaymentConfirmSheet(parsed);
  }

  void _showPaymentConfirmSheet(BanglaQrPayload qr) {
    final amountCtrl = TextEditingController(
      text: qr.amount != null && qr.amount! > 0
          ? (qr.amount! == qr.amount!.roundToDouble()
              ? qr.amount!.toInt().toString()
              : qr.amount!.toStringAsFixed(2))
          : '',
    );
    final pinCtrl = TextEditingController();
    final isAgent = qr.accountType.toUpperCase() == 'AGENT';
    final availBalance = Provider.of<WalletProvider>(context, listen: false).totalBalance;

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
          top: 22,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isAgent ? Icons.atm_rounded : Icons.qr_code_scanner_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        qr.merchantName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${qr.accountNumber} • ${qr.city} (${qr.accountType})',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: qr.isValidCrc
                        ? AppColors.categoryIncomeBg
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    qr.isValidCrc ? 'বাংলা QR ✓' : 'CRC সতর্কতা',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: qr.isValidCrc
                          ? AppColors.categoryIncomeIcon
                          : const Color(0xFFD97706),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'উপলব্ধ ব্যালেন্স: ৳${availBalance.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'পরিমাণ (৳ BDT)',
                hintText: '500',
                prefixText: '৳ ',
                suffixText: qr.isDynamic ? 'ডাইনামিক QR' : 'স্ট্যাটিক QR',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pinCtrl,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 5,
              decoration: const InputDecoration(
                labelText: '৫-সংখ্যার পিন দিন',
                hintText: '•••••',
                counterText: '',
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                var cleanAcc = qr.accountNumber.replaceAll(RegExp(r'\D'), '');
                if (cleanAcc.startsWith('8801') && cleanAcc.length == 13) {
                  cleanAcc = cleanAcc.substring(2);
                }
                if (cleanAcc.length != 11 || !RegExp(r'^01[3-9]\d{8}$').hasMatch(cleanAcc)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('সঠিক ১১-সংখ্যার প্রাপক নম্বর পাওয়া যায়নি')),
                  );
                  return;
                }
                final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
                final pin = pinCtrl.text.trim();
                if (amt <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('সঠিক পরিমাণ লিখুন')),
                  );
                  return;
                }
                final authProvider =
                    Provider.of<AuthProvider>(context, listen: false);
                if (!authProvider.verifyPin(pin)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('ভুল পিন! ৫-সংখ্যার সঠিক পিন দিন')),
                  );
                  return;
                }

                final walletProvider =
                    Provider.of<WalletProvider>(context, listen: false);
                final txProvider =
                    Provider.of<TransactionProvider>(context, listen: false);
                final budgetProvider =
                    Provider.of<BudgetProvider>(context, listen: false);

                final fee = isAgent ? (amt * 0.01) : 0.0;
                final total = amt + fee;

                if (walletProvider.totalBalance < total) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('আপনার অ্যাকাউন্টে পর্যাপ্ত ব্যালেন্স নেই!'),
                      backgroundColor: AppColors.warning,
                    ),
                  );
                  return;
                }

                final wallet = walletProvider.wallets.isNotEmpty
                    ? walletProvider.wallets.first
                    : null;

                final tx = TransactionModel(
                  id: 'tx_bqr_${DateTime.now().millisecondsSinceEpoch}',
                  title: isAgent
                      ? 'বাংলা QR ক্যাশ আউট (${qr.merchantName})'
                      : 'বাংলা QR পেমেন্ট (${qr.merchantName})',
                  amount: total,
                  fee: fee,
                  type: TransactionType.expense,
                  serviceType: isAgent
                      ? BkashServiceType.cashOut
                      : BkashServiceType.payment,
                  category: isAgent ? 'ক্যাশ আউট' : 'শপিং ও পেমেন্ট',
                  walletId: wallet?.id ?? 'w_main',
                  walletName: wallet?.name ?? 'My Cash Wallet',
                  date: DateTime.now(),
                  receiverOrSender: qr.accountNumber,
                  note: 'Bangla QR (${qr.guid})',
                );

                txProvider.addTransaction(
                  transaction: tx,
                  walletProvider: walletProvider,
                  budgetProvider: budgetProvider,
                );

                Navigator.pop(ctx);
                _showSuccessReceipt(tx, qr);
              },
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text(
                isAgent ? 'বাংলা QR ক্যাশ আউট করুন' : 'বাংলা QR পেমেন্ট করুন',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessReceipt(TransactionModel tx, BanglaQrPayload qr) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(Icons.verified_rounded, color: AppColors.income, size: 28),
            SizedBox(width: 8),
            Text('বাংলা QR সফল!', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('মার্চেন্ট: ${qr.merchantName}'),
            const SizedBox(height: 4),
            Text('অ্যাকাউন্ট: ${qr.accountNumber}'),
            const SizedBox(height: 4),
            Text(
              'মোট পরিমাণ: ৳${tx.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (tx.fee > 0) Text('চার্জ: ৳${tx.fee.toStringAsFixed(2)}'),
            const Divider(height: 20),
            Text(
              'TrxID: ${tx.trxId}',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ঠিক আছে'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final userName = auth.currentUser?.name ?? 'Abidur Rahman';
    final userPhone = auth.registeredPhone ?? '01712345678';
    final qrPayload = BanglaQrPayload.build(
      phone: userPhone,
      name: userName,
      amount: _dynamicAmount,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.qr_code_2_rounded, size: 22),
            SizedBox(width: 8),
            Text(
              'বাংলা QR (Bangla QR)',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: _TabPill(
                    label: 'আমার বাংলা QR',
                    icon: Icons.qr_code_rounded,
                    active: _selectedTab == 0,
                    onTap: () => setState(() => _selectedTab = 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TabPill(
                    label: 'QR স্ক্যান করুন',
                    icon: Icons.qr_code_scanner_rounded,
                    active: _selectedTab == 1,
                    onTap: () => setState(() => _selectedTab = 1),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: _selectedTab == 0
                  ? _buildMyBanglaQrTab(userName, userPhone, qrPayload)
                  : _buildScanBanglaQrTab(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyBanglaQrTab(
    String userName,
    String userPhone,
    String qrPayload,
  ) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              Text(
                userName,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '+88 $userPhone',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              BanglaQrView(data: qrPayload, size: 210),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _dynamicAmount > 0
                      ? 'ডাইনামিক বাংলা QR • ৳${_dynamicAmount.toStringAsFixed(0)}'
                      : 'স্ট্যাটিক বাংলা QR • যেকোনো ব্যাংক/MFS থেকে স্ক্যানযোগ্য',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _dynamicAmountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'নির্দিষ্ট পরিমাণ সেট করুন (ঐচ্ছিক)',
                  hintText: 'যেমন: 500',
                  prefixText: '৳ ',
                  suffixIcon: _dynamicAmount > 0
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _dynamicAmountController.clear();
                            setState(() => _dynamicAmount = 0);
                          },
                        )
                      : null,
                ),
                onChanged: (val) {
                  setState(() {
                    _dynamicAmount = double.tryParse(val.trim()) ?? 0;
                  });
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [100, 500, 1000, 2000].map((amt) {
                  return ActionChip(
                    label: Text('৳$amt'),
                    onPressed: () {
                      _dynamicAmountController.text = amt.toString();
                      setState(() => _dynamicAmount = amt.toDouble());
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: qrPayload));
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('বাংলা QR (EMVCo) কোড কপি হয়েছে!'),
                        backgroundColor: AppColors.income,
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('বাংলা QR কোড কপি করুন'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primaryBorder),
          ),
          child: Text(
            'EMVCo স্ট্যান্ডার্ড পেলোড (BDT 050):\n$qrPayload',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.primaryDeep,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScanBanglaQrTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF0B132B),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              SizedBox(
                width: 210,
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF10B981),
                          width: 2.5,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.qr_code_2_rounded,
                      size: 86,
                      color: Colors.white24,
                    ),
                    AnimatedBuilder(
                      animation: _scanAnimController,
                      builder: (context, child) {
                        return Positioned(
                          top: 16 + (_scanAnimController.value * 176),
                          left: 12,
                          right: 12,
                          child: Container(
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF10B981).withOpacity(0.8),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'যেকোনো বাংলা QR মার্চেন্ট বা এজেন্ট কোড ফ্রেমে রাখুন',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'দ্রুত টেস্ট / ডেমো বাংলা QR স্ক্যান',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        ..._demoMerchants.map((m) {
          final amt = (m['amount'] as double);
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            elevation: 0,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primarySurface,
                child: Icon(m['icon'] as IconData, color: AppColors.primary),
              ),
              title: Text(
                m['bnName'] as String,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: Text(
                amt > 0
                    ? 'ডাইনামিক বাংলা QR • ৳${amt.toStringAsFixed(0)}'
                    : 'স্ট্যাটিক বাংলা QR • ${m['phone']}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primary),
              onTap: () {
                final raw = BanglaQrPayload.build(
                  phone: m['phone'] as String,
                  name: m['name'] as String,
                  amount: amt,
                  accountType: m['type'] as String,
                  city: m['city'] as String,
                );
                _handleScannedRaw(raw);
              },
            ),
          );
        }),
        const SizedBox(height: 12),
        const Text(
          'অথবা বাংলা QR কোড / নম্বর ইনপুট করুন',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _pasteQrController,
          decoration: const InputDecoration(
            hintText: '000201... (Bangla QR) অথবা 01XXXXXXXXX',
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: () => _handleScannedRaw(_pasteQrController.text),
          icon: const Icon(Icons.qr_code_scanner_rounded),
          label: const Text('বাংলা QR যাচাই ও পেমেন্ট করুন'),
        ),
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? AppColors.primary : Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.primary : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
