import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../services/account_storage_service.dart';
import '../main_nav_screen.dart';
import 'bkash_exact_login_screen.dart';

class BkashRegistrationScreen extends StatefulWidget {
  const BkashRegistrationScreen({Key? key}) : super(key: key);

  @override
  State<BkashRegistrationScreen> createState() => _BkashRegistrationScreenState();
}

class _BkashRegistrationScreenState extends State<BkashRegistrationScreen> {
  int _currentStep = 1;

  final _phoneController = TextEditingController(text: '01712345678');
  final _otpController = TextEditingController(text: '482910');
  final _nidController = TextEditingController(text: '8291049281');
  final _nameController = TextEditingController(text: 'Abidur Rahman');
  final _dobController = TextEditingController(text: '15/08/1998');
  final _pinController = TextEditingController(text: '12345');
  final _confirmPinController = TextEditingController(text: '12345');

  String _selectedOperator = 'Grameenphone';
  bool _nidFrontUploaded = true;
  bool _nidBackUploaded = true;
  bool _faceVerified = true;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() {
      final detected = _detectOperator(_phoneController.text);
      if (detected != null && detected != _selectedOperator) {
        setState(() => _selectedOperator = detected);
      }
    });
  }

  String? _detectOperator(String raw) {
    final clean = raw.replaceAll(RegExp(r'\D'), '');
    if (clean.length >= 3) {
      final p3 = clean.substring(0, 3);
      if (p3 == '017' || p3 == '013') return 'Grameenphone';
      if (p3 == '018') return 'Robi';
      if (p3 == '019' || p3 == '014') return 'Banglalink';
      if (p3 == '016') return 'Airtel';
      if (p3 == '015') return 'Teletalk';
    }
    return null;
  }

  String _getOperatorBanglaName(String op) {
    switch (op) {
      case 'Grameenphone': return 'গ্রামীণফোন (017/013)';
      case 'Robi': return 'রবি (018)';
      case 'Banglalink': return 'বাংলালিংক (019/014)';
      case 'Airtel': return 'এয়ারটেল (016)';
      case 'Teletalk': return 'টেলিটক (015)';
      default: return op;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _nidController.dispose();
    _nameController.dispose();
    _dobController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  void _nextStep() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    if (_currentStep == 1) {
      final clean = AccountStorageService.cleanBdPhone(_phoneController.text);
      if (!AccountStorageService.isValidBdPhone(clean)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('সঠিক ১১ সংখ্যার মোবাইল নম্বর দিন (যেমন: 01XXXXXXXXX)')),
        );
        return;
      }

      final detected = _detectOperator(clean);
      if (detected == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('অবৈধ প্রিফিক্স! ০১৭/০১৩ গ্রামীণফোন, ০১৮ রবি, ০১৯/০১৪ বাংলালিংক, ০১৬ এয়ারটেল, ০১৫ টেলিটক।')),
        );
        return;
      }

      if (detected != _selectedOperator) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('মোবাইল নম্বর ও অপারেটর মেলেনি! $clean হলো ${_getOperatorBanglaName(detected)}-এর সিম, ${_getOperatorBanglaName(_selectedOperator)} হবে না।'),
            backgroundColor: AppColors.primaryDark,
          ),
        );
        return;
      }

      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      final ok = await auth.verifyOtp(_phoneController.text, _otpController.text);
      if (ok) {
        setState(() => _currentStep = 3);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(auth.errorMessage ?? 'ভুল OTP!')),
        );
      }
    } else if (_currentStep == 3) {
      if (_nidController.text.trim().length < 10) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('সঠিক NID নম্বর দিন')),
        );
        return;
      }
      setState(() => _currentStep = 4);
    } else if (_currentStep == 4) {
      setState(() => _currentStep = 5);
    } else if (_currentStep == 5) {
      final success = await auth.completeRegistration(
        fullName: _nameController.text.trim(),
        pin: _pinController.text.trim(),
        confirmPin: _confirmPinController.text.trim(),
      );
      if (success && mounted) {
        final walletProvider =
            Provider.of<WalletProvider>(context, listen: false);
        final txProvider =
            Provider.of<TransactionProvider>(context, listen: false);
        final phone = auth.registeredPhone ?? _phoneController.text;
        await walletProvider.resetForPhone(phone);
        await txProvider.resetForPhone(phone, walletProvider);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('অভিনন্দন! My Cash অ্যাকাউন্ট রেজিস্ট্রেশন সফল হয়েছে! এবার পিন দিয়ে লগ ইন করুন।'),
            backgroundColor: AppColors.income,
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const BkashExactLoginScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(auth.errorMessage ?? 'পিন মেলেনি!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Cash রেজিস্ট্রেশন (e-KYC)', style: TextStyle(fontSize: 16)),
        leading: _currentStep > 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                onPressed: () => setState(() => _currentStep--),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Row(
                children: List.generate(5, (index) {
                  final stepNum = index + 1;
                  final isDone = stepNum < _currentStep;
                  final isCurrent = stepNum == _currentStep;
                  return Expanded(
                    child: Container(
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: isDone || isCurrent ? AppColors.primary : AppColors.cardBorder,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              if (_currentStep == 1) ...[
                const Text('ধাপ ১: মোবাইল নম্বর ও অপারেটর', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('আপনার সচল মোবাইল নম্বর দিয়ে ওটিপি গ্রহণ করুন। নম্বর অনুযায়ী সিম মেলানো বাধ্যতামূলক।', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 24),
                const Text('মোবাইল নম্বর', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(hintText: '01XXXXXXXXX'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.sim_card_outlined, size: 14, color: AppColors.primary),
                    const SizedBox(width: 5),
                    Text(
                      'শনাক্তকৃত সিম: ${_getOperatorBanglaName(_selectedOperator)} ✓',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('অপারেটর নির্বাচন করুন', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedOperator,
                  items: [
                    DropdownMenuItem(value: 'Grameenphone', child: Text(_getOperatorBanglaName('Grameenphone'))),
                    DropdownMenuItem(value: 'Robi', child: Text(_getOperatorBanglaName('Robi'))),
                    DropdownMenuItem(value: 'Banglalink', child: Text(_getOperatorBanglaName('Banglalink'))),
                    DropdownMenuItem(value: 'Airtel', child: Text(_getOperatorBanglaName('Airtel'))),
                    DropdownMenuItem(value: 'Teletalk', child: Text(_getOperatorBanglaName('Teletalk'))),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedOperator = val);
                  },
                ),
              ],

              if (_currentStep == 2) ...[
                const Text('ধাপ ২: ৬-সংখ্যার OTP ভেরিফিকেশন', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('${_phoneController.text} নম্বরে পাঠানো কোডটি লিখুন (ডেমো কোড: 482910)।', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 24),
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, letterSpacing: 8, fontWeight: FontWeight.bold, color: AppColors.primary),
                  decoration: const InputDecoration(hintText: '482910'),
                ),
                const SizedBox(height: 14),
                const Text('সময় বাকি: 01:54 মিনিট', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],

              if (_currentStep == 3) ...[
                const Text('ধাপ ৩: জাতীয় পরিচয়পত্র (NID) যাচাই', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('আপনার স্মার্ট এনআইডি নম্বর এবং জন্মতারিখ দিন।', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 20),
                const Text('পূর্ণ নাম', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(controller: _nameController, decoration: const InputDecoration(hintText: 'আপনার নাম')),
                const SizedBox(height: 14),
                const Text('NID নম্বর (১০ বা ১৭ সংখ্যা)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(controller: _nidController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '10/17 সংখ্যার NID')),
                const SizedBox(height: 14),
                const Text('জন্মতারিখ', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(controller: _dobController, decoration: const InputDecoration(hintText: 'দিন/মাস/বছর')),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(border: Border.all(color: AppColors.cardBorder), borderRadius: BorderRadius.circular(12), color: Colors.white),
                        child: const Column(children: [Icon(Icons.credit_card, color: AppColors.primary), SizedBox(height: 4), Text('NID সামনের দিক ✓', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))]),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(border: Border.all(color: AppColors.cardBorder), borderRadius: BorderRadius.circular(12), color: Colors.white),
                        child: const Column(children: [Icon(Icons.credit_card_outlined, color: AppColors.primary), SizedBox(height: 4), Text('NID পেছনের দিক ✓', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))]),
                      ),
                    ),
                  ],
                ),
              ],

              if (_currentStep == 4) ...[
                const Text('ধাপ ৪: চেহারা স্ক্যান ও লাইভনেস টেস্ট', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('ক্যামেরার সামনে মুখ স্থির রাখুন এবং চোখের পলক ফেলুন।', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 30),
                Center(
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 3),
                      color: AppColors.primarySurface,
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.face_retouching_natural_rounded, size: 70, color: AppColors.primary),
                        SizedBox(height: 6),
                        Text('চেহারা চিহ্নিত হয়েছে ✓', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
                      ],
                    ),
                  ),
                ),
              ],

              if (_currentStep == 5) ...[
                const Text('ধাপ ৫: নতুন ৫-সংখ্যার পিন (PIN) সেট করুন', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('লেনদেন নিশ্চিত করতে ৫ সংখ্যার গোপন পিন সেট করুন।', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 24),
                const Text('নতুন পিন দিন', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  maxLength: 5,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: '•••••'),
                ),
                const SizedBox(height: 10),
                const Text('পিন নিশ্চিত করুন', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: _confirmPinController,
                  obscureText: true,
                  maxLength: 5,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: '•••••'),
                ),
              ],

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _nextStep,
                child: Text(
                  _currentStep == 5 ? 'রেজিস্ট্রেশন সম্পন্ন করুন' : 'পরবর্তী ধাপ',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              if (_currentStep == 1) ...[
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () {
                      final auth = Provider.of<AuthProvider>(context, listen: false);
                      auth.completeRegistration(fullName: 'Abidur Rahman', pin: '12345', confirmPin: '12345');
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const BkashExactLoginScreen()),
                      );
                    },
                    child: const Text(
                      'ইতিমধ্যে অ্যাকাউন্ট আছে? সরাসরি লগ ইন করুন →',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

