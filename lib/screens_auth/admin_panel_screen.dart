import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../services/local_storage_service.dart';
import '../widgets/gradient_button.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  late TextEditingController _rzpKeyController;

  @override
  void initState() {
    super.initState();
    _rzpKeyController = TextEditingController(
      text: LocalStorageService.getRazorpayKey(),
    );
  }

  @override
  void dispose() {
    _rzpKeyController.dispose();
    super.dispose();
  }

  Future<void> _saveKey() async {
    final key = _rzpKeyController.text.trim();
    if (!key.startsWith('rzp_')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid Key! Razorpay Key must start with rzp_live_ or rzp_test_'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    await LocalStorageService.saveRazorpayKey(key);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Razorpay Live Key saved & activated successfully!'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }

  Future<void> _resetDefaultKey() async {
    _rzpKeyController.text = AppConstants.defaultRazorpayKey;
    await LocalStorageService.saveRazorpayKey(AppConstants.defaultRazorpayKey);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reset to default test key.'),
        backgroundColor: AppTheme.neonPurple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final registeredCount = LocalStorageService.getRegisteredUsers().length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Control Panel'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.bgCardDark,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.neonPurple.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.payment_rounded, color: AppTheme.neonPink),
                      SizedBox(width: 8),
                      Text(
                        'Razorpay Live Gateway Config',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Enter your live Razorpay Key ID (rzp_live_...) below. All customer Pro Plan payments will go directly to your Razorpay account.',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _rzpKeyController,
                    decoration: const InputDecoration(
                      labelText: 'Razorpay Key ID',
                      hintText: 'rzp_live_xxxxxxxxxxxxxx',
                      prefixIcon: Icon(Icons.vpn_key_outlined, color: AppTheme.neonPurple),
                    ),
                  ),
                  const SizedBox(height: 18),
                  GradientButton(
                    label: 'Save Live Key ID',
                    icon: Icons.check_circle_outline,
                    onPressed: _saveKey,
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: _resetDefaultKey,
                      child: const Text(
                        'Reset to Default Test Key',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.bgCardDark,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Local Registered Accounts',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                  ),
                  Text(
                    '$registeredCount Users',
                    style: const TextStyle(
                      color: AppTheme.successGreen,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
