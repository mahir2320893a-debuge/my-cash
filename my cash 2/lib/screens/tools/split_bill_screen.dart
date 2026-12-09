import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../services/account_storage_service.dart';

class SplitBillScreen extends StatefulWidget {
  const SplitBillScreen({Key? key}) : super(key: key);

  @override
  State<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends State<SplitBillScreen> {
  final TextEditingController _eventCtrl =
      TextEditingController(text: 'টিম ডিনার / আড্ডা');
  final TextEditingController _totalCtrl = TextEditingController(text: '2400');
  final TextEditingController _friendPhoneCtrl = TextEditingController();

  final List<Map<String, dynamic>> _friends = [
    {'name': 'সাকিব', 'phone': '01911234567', 'selected': true},
    {'name': 'রাকিব', 'phone': '01733445566', 'selected': true},
    {'name': 'তানভীর', 'phone': '01822334455', 'selected': true},
  ];

  @override
  void dispose() {
    _eventCtrl.dispose();
    _totalCtrl.dispose();
    _friendPhoneCtrl.dispose();
    super.dispose();
  }

  void _addFriend() {
    final clean = AccountStorageService.cleanBdPhone(_friendPhoneCtrl.text);
    if (!AccountStorageService.isValidBdPhone(clean)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('সঠিক ১১-সংখ্যার মোবাইল নম্বর দিন (01XXXXXXXXX)'),
        ),
      );
      return;
    }
    setState(() {
      _friends.add({'name': 'বন্ধু', 'phone': clean, 'selected': true});
      _friendPhoneCtrl.clear();
    });
  }

  Future<void> _sendSplitRequests() async {
    final total = double.tryParse(_totalCtrl.text.trim()) ?? 0;
    final selected = _friends.where((f) => f['selected'] == true).toList();
    if (total <= 0 || selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('মোট বিল ও কমপক্ষে ১ জন বন্ধু নির্বাচন করুন')),
      );
      return;
    }
    for (final f in selected) {
      if (!AccountStorageService.isValidBdPhone(f['phone'] as String)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('সব বন্ধুর নম্বর অবশ্যই ১১ সংখ্যার হতে হবে')),
        );
        return;
      }
    }

    final perPerson = total / (selected.length + 1);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);
    final myPhone =
        AccountStorageService.cleanBdPhone(auth.registeredPhone ?? '01712345678');
    final event = _eventCtrl.text.trim().isEmpty
        ? 'বিল স্প্লিট'
        : _eventCtrl.text.trim();

    for (final f in selected) {
      final phone = f['phone'] as String;
      final trx =
          '9SB${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      await AccountStorageService.queueIncomingRequest(
        toPhone: phone,
        item: IncomingRequestItem(
          from: myPhone,
          amount: perPerson,
          note: '$event - আপনার অংশ ৳${perPerson.toStringAsFixed(0)}',
          trxId: trx,
        ),
      );
    }

    txProvider.addTransaction(
      transaction: TransactionModel(
        id: 'tx_split_${DateTime.now().millisecondsSinceEpoch}',
        title: 'বিল স্প্লিট: $event (${selected.length} জন)',
        amount: 0,
        type: TransactionType.transfer,
        category: 'অন্যান্য',
        walletId: walletProvider.wallets.isNotEmpty
            ? walletProvider.wallets.first.id
            : 'w_main',
        walletName: walletProvider.wallets.isNotEmpty
            ? walletProvider.wallets.first.name
            : 'My Cash Wallet',
        date: DateTime.now(),
        note: 'প্রতি জন ৳${perPerson.toStringAsFixed(2)}',
      ),
      walletProvider: walletProvider,
    );

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '🍕 ${selected.length} জন বন্ধুর কাছে জনপ্রতি ৳${perPerson.toStringAsFixed(2)} বিল স্প্লিট রিকোয়েস্ট পাঠানো হয়েছে!',
        ),
        backgroundColor: AppColors.income,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = double.tryParse(_totalCtrl.text.trim()) ?? 0;
    final selectedCount = _friends.where((f) => f['selected'] == true).length;
    final perPerson = total > 0 ? total / (selectedCount + 1) : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('বিল স্প্লিট (Split Bill)',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _eventCtrl,
              decoration: const InputDecoration(labelText: 'ইভেন্ট / বিলের নাম'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _totalCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'মোট বিল (৳)',
                prefixText: '৳ ',
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primaryBorder),
              ),
              child: Text(
                'আপনি সহ মোট ${selectedCount + 1} জন • জনপ্রতি ৳${perPerson.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDeep,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'বন্ধুদের নির্বাচন করুন',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 8),
            ..._friends.asMap().entries.map((entry) {
              final idx = entry.key;
              final f = entry.value;
              final selected = f['selected'] == true;
              return CheckboxListTile(
                value: selected,
                activeColor: AppColors.primary,
                title: Text('${f['name']} (${f['phone']})'),
                secondary: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => _friends.removeAt(idx)),
                ),
                onChanged: (val) =>
                    setState(() => _friends[idx]['selected'] = val ?? false),
              );
            }),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _friendPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: 'বন্ধুর ১১-সংখ্যার নম্বর (01XXXXXXXXX)',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addFriend,
                  child: const Text('+ যোগ'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _sendSplitRequests,
              icon: const Icon(Icons.send_rounded),
              label: const Text('নির্বাচিত বন্ধুদের রিকোয়েস্ট পাঠান'),
            ),
          ],
        ),
      ),
    );
  }
}
