import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../screens_auth/login_screen.dart';
import '../screens_auth/paywall_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showInfoSheet(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                content,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showRedeemDialog(BuildContext context) {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Redeem Promo Code'),
        content: TextField(
          controller: codeController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'Enter code (e.g. AI50PRO)',
            prefixIcon: Icon(Icons.confirmation_number_outlined),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.neonPink),
            onPressed: () async {
              final code = codeController.text.trim().toUpperCase();
              Navigator.pop(ctx);
              if (code == 'AI50PRO' || code == 'PROFREE2026') {
                await context.read<AppStateProvider>().activateProSubscription('Promo Pro VIP');
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🎉 Promo Code Applied! Pro Features Unlocked.'),
                    backgroundColor: AppTheme.successGreen,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invalid or expired promo code.'),
                    backgroundColor: AppTheme.errorRed,
                  ),
                );
              }
            },
            child: const Text('Redeem', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final langs = ['English', 'অসমীয়া (Assamese)', 'हिन्दी (Hindi)'];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Language Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: langs
              .map(
                (lang) => ListTile(
                  title: Text(lang, style: const TextStyle(color: AppTheme.textPrimary)),
                  trailing: context.read<AppStateProvider>().selectedLanguage == lang
                      ? const Icon(Icons.check_circle, color: AppTheme.neonPink)
                      : null,
                  onTap: () {
                    context.read<AppStateProvider>().setLanguage(lang);
                    Navigator.pop(ctx);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Premium Upfoto-style Gradient Pro Banner Card
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PaywallScreen(isFromLogin: false)),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.neonPurple.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                appState.isProUser ? 'AI Studio PRO' : AppConstants.appShortName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppTheme.neonPurple,
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            appState.isProUser
                                ? 'Active Plan: ${appState.proPlanType}'
                                : 'Unlock all features & no ads',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.diamond_rounded,
                      color: Colors.white,
                      size: 56,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // User Account Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCardDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppTheme.neonPurple.withValues(alpha: 0.25),
                    child: Text(
                      appState.userName.isNotEmpty ? appState.userName[0].toUpperCase() : 'C',
                      style: const TextStyle(
                        color: AppTheme.neonPink,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appState.userName,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appState.userEmail.isNotEmpty ? appState.userEmail : 'Studio Member',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await appState.logoutUser();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    child: const Text(
                      'Logout',
                      style: TextStyle(color: AppTheme.errorRed, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Main Settings Menu Card (Matches Reference Design)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.bgCardDark,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: Column(
                children: [
                  _buildSettingTile(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Feedback or Suggestions',
                    onTap: () => _showInfoSheet(
                      context,
                      'Feedback & Support',
                      'Have an idea to make AI Photo Enhancer & BG Remover even better? Reach out to our support team anytime at support@aiphotoenhancer.app. We respond within 24 hours!',
                    ),
                  ),
                  _buildSettingTile(
                    icon: Icons.share_rounded,
                    title: 'Share App',
                    onTap: () {
                      Share.share(
                        'Transform blurry photos into 4K HD & remove backgrounds instantly with ${AppConstants.appName}!',
                      );
                    },
                  ),
                  _buildSettingTile(
                    icon: Icons.help_outline_rounded,
                    title: 'FAQ',
                    onTap: () => _showInfoSheet(
                      context,
                      'Frequently Asked Questions',
                      '1. How does AI Enhance work?\nOur native image processing engine sharpens edges, balances contrast, and restores clarity directly on your device.\n\n2. How do I remove watermarks & ads?\nUpgrade to Monthly Pro (₹99) or Yearly Pro (₹999) for unlimited watermark-free HD exports.',
                    ),
                  ),
                  _buildSettingTile(
                    icon: Icons.thumb_up_alt_outlined,
                    title: 'Rate Us',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Thank you for rating us 5 Stars! ⭐⭐⭐⭐⭐'),
                          backgroundColor: AppTheme.successGreen,
                        ),
                      );
                    },
                  ),
                  _buildSettingTile(
                    icon: Icons.language_rounded,
                    title: 'Language Options',
                    subtitle: appState.selectedLanguage,
                    onTap: () => _showLanguageDialog(context),
                  ),
                  _buildSettingTile(
                    icon: Icons.description_outlined,
                    title: 'Terms of Use',
                    onTap: () => _showInfoSheet(
                      context,
                      'Terms of Use',
                      'By using ${AppConstants.appName}, you confirm that you own the rights to the photos you edit. Pro subscriptions unlock unlimited local processing, ad-free usage, and watermark-free downloads.',
                    ),
                  ),
                  _buildSettingTile(
                    icon: Icons.verified_user_outlined,
                    title: 'Privacy Policy',
                    onTap: () => _showInfoSheet(
                      context,
                      'Privacy Policy',
                      'Your privacy comes first. All photo enhancements, retouching, and background removals are processed locally on your device. We never upload or sell your personal photos.',
                    ),
                  ),
                  _buildSettingTile(
                    icon: Icons.confirmation_number_outlined,
                    title: 'Redeem Code',
                    onTap: () => _showRedeemDialog(context),
                  ),
                  _buildSettingTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Version',
                    subtitle: 'V 1.0.0',
                    showDivider: false,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    bool showDivider = true,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.bgCardElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.textPrimary, size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                )
              : null,
          trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 20),
        ),
        if (showDivider)
          const Divider(
            color: AppTheme.borderSubtle,
            height: 1,
            indent: 70,
            endIndent: 18,
          ),
      ],
    );
  }
}
