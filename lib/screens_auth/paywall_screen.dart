import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../screens_main/main_navigation_screen.dart';
import '../services/razorpay_service.dart';
import '../widgets/gradient_button.dart';

class PaywallScreen extends StatefulWidget {
  final bool isFromLogin;

  const PaywallScreen({super.key, this.isFromLogin = true});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _isYearlySelected = true;
  late RazorpayService _razorpayService;

  @override
  void initState() {
    super.initState();
    _razorpayService = RazorpayService();
    _razorpayService.init(
      onSuccess: _onPaymentSuccess,
      onError: _onPaymentError,
    );
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  Future<void> _onPaymentSuccess() async {
    final planName = _isYearlySelected ? 'Yearly Pro (₹999)' : 'Monthly Pro (₹99)';
    await context.read<AppStateProvider>().activateProSubscription(planName);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎉 $planName Activated! Watermark & Ads Removed.'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
    _goToHome();
  }

  void _onPaymentError(String error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment Failed: $error'),
        backgroundColor: AppTheme.errorRed,
      ),
    );
  }

  void _goToHome() {
    if (widget.isFromLogin) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    } else {
      Navigator.pop(context);
    }
  }

  void _startPayment() {
    final appState = context.read<AppStateProvider>();
    _razorpayService.openCheckout(
      isYearly: _isYearlySelected,
      userName: appState.userName,
      userContact: appState.userEmail,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Skip Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _goToHome,
                    style: TextButton.styleFrom(
                      backgroundColor: AppTheme.bgCardElevated,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: AppTheme.borderSubtle),
                      ),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.proGoldGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonPink.withValues(alpha: 0.4),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.diamond_rounded, color: Colors.white, size: 42),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Unlock AI Studio PRO',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Unlimited 4K Enhancer, Instant BG Remover & Zero Watermark',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
                    ),
                    const SizedBox(height: 22),

                    // Pro vs Free Feature Comparison Box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCardDark,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Column(
                        children: [
                          _buildCompareRow('Daily AI Edits', '3 / Day', 'UNLIMITED'),
                          const Divider(color: AppTheme.borderSubtle, height: 20),
                          _buildCompareRow('Watermark on Photos', 'Yes', 'NO WATERMARK'),
                          const Divider(color: AppTheme.borderSubtle, height: 20),
                          _buildCompareRow('4K Ultra HD Export', 'Standard', '4K STUDIO HD'),
                          const Divider(color: AppTheme.borderSubtle, height: 20),
                          _buildCompareRow('Ad-Free Experience', 'Ads Shown', '100% AD-FREE'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Yearly Plan Card (₹999)
                    _buildPlanCard(
                      isSelected: _isYearlySelected,
                      title: 'Yearly Pro Plan',
                      price: '${AppConstants.yearlyPlanDisplayPrice} / Year',
                      subtitle: 'Just ₹83/month • Save 50% Today',
                      badge: 'BEST VALUE • 50% OFF',
                      onTap: () => setState(() => _isYearlySelected = true),
                    ),
                    const SizedBox(height: 12),

                    // Monthly Plan Card (₹99)
                    _buildPlanCard(
                      isSelected: !_isYearlySelected,
                      title: 'Monthly Pro Plan',
                      price: '${AppConstants.monthlyPlanDisplayPrice} / Month',
                      subtitle: 'Full Pro access billed monthly',
                      badge: 'POPULAR',
                      onTap: () => setState(() => _isYearlySelected = false),
                    ),
                    const SizedBox(height: 24),

                    GradientButton(
                      label: _isYearlySelected
                          ? 'Continue with Yearly Pro (₹999)'
                          : 'Continue with Monthly Pro (₹99)',
                      icon: Icons.bolt_rounded,
                      onPressed: _startPayment,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Secured by Razorpay • UPI, Cards, Netbanking & Wallets',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 11.5),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompareRow(String feature, String freeVal, String proVal) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Text(
            feature,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            freeVal,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            proVal,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppTheme.neonPink,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required bool isSelected,
    required String title,
    required String price,
    required String subtitle,
    required String badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.bgCardElevated : AppTheme.bgCardDark,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppTheme.neonPink : AppTheme.borderSubtle,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppTheme.neonPink : AppTheme.textMuted,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
