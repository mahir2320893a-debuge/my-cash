import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({Key? key}) : super(key: key);

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'text':
          'আসসালামু আলাইকুম! আমি আপনার **My Cash AI সহকারী**।\nআপনার ব্যালেন্স, আয়-ব্যয়, বাজেট বা সঞ্চয় নিয়ে যেকোনো প্রশ্ন করতে পারেন।',
    },
  ];

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _sendMessage([String? preset]) {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty) return;
    _inputController.clear();

    final wallet = Provider.of<WalletProvider>(context, listen: false);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);

    setState(() {
      _messages.add({'isUser': true, 'text': text});
      _messages.add({
        'isUser': false,
        'text': _generateReply(
          text,
          wallet.totalBalance,
          txProvider.totalIncome,
          txProvider.totalExpenses,
          txProvider.transactions.length,
        ),
      });
    });
  }

  String _generateReply(
    String query,
    double balance,
    double income,
    double expense,
    int txCount,
  ) {
    final q = query.toLowerCase();
    if (q.contains('ব্যালেন্স') || q.contains('balance') || q.contains('টাকা')) {
      return 'আপনার বর্তমান মোট ব্যালেন্স ৳${balance.toStringAsFixed(2)}। মোট আয় ৳${income.toStringAsFixed(0)} এবং ব্যয় ৳${expense.toStringAsFixed(0)}।';
    }
    if (q.contains('খরচ') || q.contains('expense') || q.contains('ব্যয়')) {
      final ratio = income > 0 ? ((expense / income) * 100).toStringAsFixed(1) : '0';
      return 'এ পর্যন্ত মোট $txCountটি লেনদেনে আপনার ব্যয় হয়েছে ৳${expense.toStringAsFixed(2)} (মোট আয়ের $ratio%)। অপ্রয়োজনীয় খরচ কমাতে বাজেট প্ল্যানার ব্যবহার করতে পারেন।';
    }
    if (q.contains('সঞ্চয়') || q.contains('save') || q.contains('savings')) {
      final suggested = (balance * 0.2).toStringAsFixed(0);
      return '৫০-৩০-২০ নিয়ম অনুযায়ী আপনার ব্যালেন্সের ২০% অর্থাৎ প্রায় ৳$suggested সেভিংস গোলে জমা রাখা উচিত।';
    }
    if (q.contains('qr') || q.contains('কিউআর')) {
      return 'বটম নেভিগেশনের মাঝের "বাংলা QR" বাটনে চাপ দিয়ে আপনি যেকোনো বাংলা QR স্ক্যান করে পেমেন্ট করতে পারবেন অথবা নিজের বাংলা QR দেখাতে পারবেন।';
    }
    return 'আপনার অ্যাকাউন্ট সারসংক্ষেপ:\n• বর্তমান ব্যালেন্স: ৳${balance.toStringAsFixed(2)}\n• মোট আয়: ৳${income.toStringAsFixed(0)}\n• মোট ব্যয়: ৳${expense.toStringAsFixed(0)}\nআরও জানতে ব্যালেন্স, খরচ, সঞ্চয় বা বাংলা QR নিয়ে প্রশ্ন করুন।';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.smart_toy_rounded, size: 22),
            SizedBox(width: 8),
            Text('My Cash AI সহকারী', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Row(
              children: [
                'আমার ব্যালেন্স কত?',
                'মোট খরচ কত?',
                'সঞ্চয়ের পরামর্শ দাও',
                'বাংলা QR কীভাবে কাজ করে?',
              ].map((q) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(q, style: const TextStyle(fontSize: 12)),
                    backgroundColor: AppColors.primarySurface,
                    onPressed: () => _sendMessage(q),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['isUser'] == true;
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: isUser
                          ? null
                          : Border.all(color: AppColors.primaryBorder),
                    ),
                    child: Text(
                      msg['text'] as String,
                      style: TextStyle(
                        color: isUser ? Colors.white : AppColors.textPrimary,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'আপনার প্রশ্ন লিখুন...',
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _sendMessage(),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
