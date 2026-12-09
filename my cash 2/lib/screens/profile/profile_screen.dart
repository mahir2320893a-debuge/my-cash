import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../services/account_storage_service.dart';
import '../auth/bkash_exact_login_screen.dart';
import '../auth/bkash_registration_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _biometricEnabled = true;
  bool _dailyReminders = true;
  bool _budgetAlerts = true;
  List<SavedAccountInfo> _savedAccounts = [];

  @override
  void initState() {
    super.initState();
    _loadSavedAccounts();
  }

  Future<void> _loadSavedAccounts() async {
    final list = await AccountStorageService.getSavedAccounts();
    if (mounted) {
      setState(() => _savedAccounts = list);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U',
                      style: const TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Your Name',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'you@example.com',
                          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                    onPressed: () {
                      final nameController = TextEditingController(text: user?.name);
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Edit Profile Name'),
                          content: TextField(
                            controller: nameController,
                            decoration: const InputDecoration(labelText: 'Name'),
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                            ElevatedButton(
                              onPressed: () {
                                if (nameController.text.trim().isNotEmpty) {
                                  auth.updateProfile(name: nameController.text.trim());
                                  Navigator.pop(ctx);
                                }
                              },
                              child: const Text('Save'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionHeader('Security & Preferences'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Fingerprint / Biometric Unlock'),
                    subtitle: const Text('Quick and secure biometric authentication'),
                    secondary: const Icon(Icons.fingerprint_rounded, color: AppColors.primary),
                    value: _biometricEnabled,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _biometricEnabled = val),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Daily Expense Reminder'),
                    subtitle: const Text('Receive a prompt at 9:00 PM to record spending'),
                    secondary: const Icon(Icons.alarm_rounded, color: AppColors.primary),
                    value: _dailyReminders,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _dailyReminders = val),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Budget Overrun Alerts'),
                    subtitle: const Text('Notify when spending reaches 80% of limit'),
                    secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                    value: _budgetAlerts,
                    activeColor: AppColors.primary,
                    onChanged: (val) => setState(() => _budgetAlerts = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionHeader('সংরক্ষিত অ্যাকাউন্ট (সুইচ করুন)'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'একাধিক নম্বরে লেনদেন পরীক্ষা করুন',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          auth.resetRegistrationForTesting();
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (_) => const BkashRegistrationScreen()),
                            (route) => false,
                          );
                        },
                        icon: const Icon(Icons.add_circle_outline, size: 16),
                        label: const Text('+ নতুন নম্বর'),
                      ),
                    ],
                  ),
                  if (_savedAccounts.isEmpty)
                    const Text(
                      '+ নতুন নম্বর থেকে আরেকটি অ্যাকাউন্ট যোগ করুন',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _savedAccounts.map((acc) {
                        final isCurrent =
                            AccountStorageService.cleanBdPhone(auth.registeredPhone ?? '') ==
                                acc.phone;
                        return ChoiceChip(
                          label: Text('${acc.name} (${acc.phone})'),
                          selected: isCurrent,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isCurrent ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          onSelected: (_) async {
                            if (isCurrent) return;
                            final walletProvider = Provider.of<WalletProvider>(
                                context,
                                listen: false);
                            final txProvider = Provider.of<TransactionProvider>(
                                context,
                                listen: false);
                            await auth.switchAccount(acc);
                            await walletProvider.loadForPhone(acc.phone);
                            final received = await txProvider.loadForPhone(
                                acc.phone, walletProvider);
                            if (!mounted) return;
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(received > 0
                                    ? '✓ ${acc.name} অ্যাকাউন্টে সুইচ হয়েছে ও $receivedটি নতুন টাকা রিসিভ হয়েছে!'
                                    : '✓ ${acc.name} (${acc.phone}) অ্যাকাউন্টে সুইচ হয়েছে'),
                                backgroundColor: AppColors.income,
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionHeader('Data & Cloud Sync'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.cloud_sync_outlined, color: AppColors.primary),
                    title: const Text('Cloud Backup & Sync'),
                    subtitle: const Text('Last synced today at 8:45 PM'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('All data synced with cloud securely!'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.file_upload_outlined, color: AppColors.primary),
                    title: const Text('Export Data (CSV / JSON)'),
                    subtitle: const Text('Backup all wallets and transactions'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Export file generated in Downloads!'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Log Out'),
                    content: const Text('Are you sure you want to log out of My Cash?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          auth.logout();
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const BkashExactLoginScreen()),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                        child: const Text('Log Out'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.logout_rounded, color: AppColors.primary),
              label: const Text('Log Out', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                auth.resetRegistrationForTesting();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const BkashRegistrationScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
              label: const Text('Reset e-KYC (নতুন রেজিস্ট্রেশন পরীক্ষা)', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.cardBorder),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'My Cash v1.0.0 • Powered by Flutter',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

