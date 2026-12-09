import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../main_nav_screen.dart';
import 'bkash_registration_screen.dart';

class BkashExactLoginScreen extends StatefulWidget {
  const BkashExactLoginScreen({Key? key}) : super(key: key);

  @override
  State<BkashExactLoginScreen> createState() => _BkashExactLoginScreenState();
}

class _BkashExactLoginScreenState extends State<BkashExactLoginScreen> {
  String _pin = '';
  bool _isBangla = true;
  bool _showBiometricSetup = false;

  String get _accountNumber {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.registeredPhone != null && auth.registeredPhone!.isNotEmpty) {
      return '+88 ${auth.registeredPhone}';
    }
    return '+88 01712-345678';
  }

  void _onKeyPressed(String val) {
    if (_pin.length < 5) {
      setState(() => _pin += val);
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  void _onClear() {
    setState(() => _pin = '');
  }

  void _handleNext() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isRegistered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('রেজিস্ট্রেশন ছাড়া অ্যাপ ব্যবহার করা যাবে না। অনুগ্রহ করে রেজিস্ট্রেশন করুন।')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BkashRegistrationScreen()),
      );
      return;
    }

    if (_pin.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('অনুগ্রহ করে ৫-সংখ্যার পিন দিন')),
      );
      return;
    }

    final success = await auth.login(_accountNumber, _pin);

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavScreen()),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'ভুল পিন!')),
      );
    }
  }

  void _openBiometricDialog() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isRegistered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('প্রথমে e-KYC দিয়ে রেজিস্ট্রেশন সম্পন্ন করুন!')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BkashRegistrationScreen()),
      );
      return;
    }
    setState(() => _showBiometricSetup = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_showBiometricSetup) {
      return _buildBiometricSetupScreen();
    }
    return _buildLoginWithKeypadScreen();
  }

  Widget _buildLoginWithKeypadScreen() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: () {
                      final auth = Provider.of<AuthProvider>(context, listen: false);
                      auth.resetRegistrationForTesting();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const BkashRegistrationScreen()),
                      );
                    },
                  ),
                  Row(
                    children: [

                      GestureDetector(
                        onTap: () => setState(() => _isBangla = !_isBangla),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.primary, width: 1.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _isBangla ? 'English' : 'বাংলা',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      IconButton(
                        icon: const Icon(Icons.qr_code_2_rounded, color: AppColors.primary, size: 26),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.change_history_rounded,
                        color: AppColors.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 18),

                    const Text(
                      'Log In',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'to your My Cash account',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 28),

                    const Text(
                      'Account Number',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _accountNumber,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'My Cash PIN',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder, width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _pin.isEmpty ? 'Enter My Cash PIN' : '• ' * _pin.length,
                              style: TextStyle(
                                fontSize: _pin.isEmpty ? 15 : 22,
                                color: _pin.isEmpty ? AppColors.textMuted : AppColors.primary,
                                fontWeight: _pin.isEmpty ? FontWeight.normal : FontWeight.bold,
                                letterSpacing: _pin.isEmpty ? 0 : 4,
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: _openBiometricDialog,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              child: const Icon(
                                Icons.fingerprint_rounded,
                                color: AppColors.primary,
                                size: 28,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('PIN reset instructions sent to your phone!')),
                          );
                        },
                        child: const Text(
                          'Forgot PIN? Try PIN Reset',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () {
                        final auth = Provider.of<AuthProvider>(context, listen: false);
                        auth.resetRegistrationForTesting();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const BkashRegistrationScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.primaryBorder, width: 1.2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.person_add_alt_1_rounded, color: AppColors.primary, size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'নতুন অ্যাকাউন্ট রেজিস্ট্রেশন',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'অ্যাকাউন্ট নেই? জাতীয় পরিচয়পত্র দিয়ে খুলুন',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Row(
                              children: [
                                Text(
                                  'নিবন্ধন',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 12),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            GestureDetector(
              onTap: _handleNext,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                color: _pin.length == 5 ? AppColors.primary : const Color(0xFF94A3B8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isBangla ? 'পরবর্তী' : 'Next',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                  ],
                ),
              ),
            ),

            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Column(
                children: [
                  _buildKeypadRow(['1', '2', '3']),
                  _buildKeypadRow(['4', '5', '6']),
                  _buildKeypadRow(['7', '8', '9']),
                  Row(
                    children: [
                      _buildSpecialKey(Icons.close_rounded, _onClear),
                      _buildNumberKey('0'),
                      _buildSpecialKey(Icons.backspace_outlined, _onBackspace),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> keys) {
    return Row(
      children: keys.map((k) => _buildNumberKey(k)).toList(),
    );
  }

  Widget _buildNumberKey(String number) {
    return Expanded(
      child: InkWell(
        onTap: () => _onKeyPressed(number),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.keypadText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialKey(IconData icon, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          child: Icon(icon, size: 22, color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _buildBiometricSetupScreen() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: AppColors.primary,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                    onPressed: () => setState(() => _showBiometricSetup = false),
                  ),
                  const Expanded(
                    child: Text(
                      'Touch/Face ID',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primaryBorder, width: 2),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.face_retouching_natural_rounded,
                          size: 70,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text(
                      'Enable Touch/Face ID',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Touch/Face ID of your handset will be used for\nlogin',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 32),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Icon(Icons.shield_outlined, color: AppColors.primary, size: 24),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Information Secured', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                SizedBox(height: 4),
                                Text(
                                  'My Cash will not store Touch/Face ID information from your handset',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Icon(Icons.person_add_alt_outlined, color: AppColors.primary, size: 24),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Add Your Touch/Face ID Only', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                SizedBox(height: 4),
                                Text(
                                  "To keep personal information safe, do not add other's Touch/Face ID in your handset",
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            GestureDetector(
              onTap: () async {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                await auth.loginWithBiometrics();
                if (mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const MainNavScreen()),
                  );
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                color: AppColors.primary,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Next', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

