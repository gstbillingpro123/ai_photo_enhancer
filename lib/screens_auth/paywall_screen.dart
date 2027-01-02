import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../screens_main/main_navigation_screen.dart';

class PaywallScreen extends StatefulWidget {
  final bool isFromLogin;

  const PaywallScreen({super.key, this.isFromLogin = false});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _isYearly = true;
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('is_pro_user', true);
  if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Welcome to AI Studio PRO! Unlimited 4K unlocked.'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
    _finishPaywall();
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment cancelled or failed: ${response.message ?? ''}'),
        backgroundColor: AppTheme.errorRed,
      ),
    );
  }

  void _startRazorpayCheckout() {
    final int amountPaise = _isYearly ? 99900 : 9900;
    final String planDesc = _isYearly ? 'Yearly Pro Plan (₹999)' : 'Monthly Pro Plan (₹99)';

    final options = {
      'key': AppConstants.razorpayKeyId,
      'amount': amountPaise,
      'currency': 'INR',
      'name': AppConstants.appName,
      'description': planDesc,
      'theme': {'color': '#EC4899'},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Checkout error: $e'), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  void _finishPaywall() {
    if (widget.isFromLogin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.bgCardElevated,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  ),
                  onPressed: _finishPaywall,
                  child: const Text(
                    'Skip',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.proGoldGradient,
                ),
                child: const Icon(Icons.diamond_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 14),
              const Text(
                'Unlock AI Studio PRO',
                style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              const Text(
                'Unlimited 4K Enhancer, Instant BG Remover & Zero Watermark',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.bgCardDark,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: const Column(
                  children: [
                    _CompareRow('Daily AI Edits', '3 / Day', 'UNLIMITED'),
                    Divider(color: AppTheme.borderSubtle, height: 18),
                    _CompareRow('Watermark on Photos', 'Yes', 'NO WATERMARK'),
                    Divider(color: AppTheme.borderSubtle, height: 18),
                    _CompareRow('4K Ultra HD Export', 'Standard', '4K STUDIO HD'),
                    Divider(color: AppTheme.borderSubtle, height: 18),
                    _CompareRow('Ad-Free Experience', 'Ads Shown', '100% AD-FREE'),
                  ],
                ),
              ),
              const Spacer(),

              GestureDetector(
                onTap: () => setState(() => _isYearly = true),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCardDark,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _isYearly ? AppTheme.neonPink : AppTheme.borderSubtle,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isYearly ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: _isYearly ? AppTheme.neonPink : AppTheme.textMuted,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Yearly Pro Plan',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15.5),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Just ₹83/month • Save 50% Today',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        '₹999 / Year',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              GestureDetector(
                onTap: () => setState(() => _isYearly = false),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCardDark,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: !_isYearly ? AppTheme.neonPink : AppTheme.borderSubtle,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        !_isYearly ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: !_isYearly ? AppTheme.neonPink : AppTheme.textMuted,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Monthly Pro Plan',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15.5),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Full Pro access billed monthly',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        '₹99 / Month',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: _startRazorpayCheckout,
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        _isYearly
                            ? '⚡ Continue with Yearly Pro (₹999)'
                            : '⚡ Continue with Monthly Pro (₹99)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Secured by Razorpay • UPI, Cards, Netbanking & Wallets',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  final String feature;
  final String freeVal;
  final String proVal;

  const _CompareRow(this.feature, this.freeVal, this.proVal);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(feature, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ),
        Expanded(
          child: Text(
            freeVal,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            proVal,
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppTheme.neonPink, fontWeight: FontWeight.w900, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
