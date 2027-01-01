import 'dart:async';
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../screens_auth/paywall_screen.dart';
import '../services/remote_catalog_service.dart';

class WatchAdGate {
  /// Returns true if user watched the ad (or is already a PRO user), false if cancelled.
  static Future<bool> ensureAdWatchedOrPro(
    BuildContext context, {
    required bool isProUser,
    required String actionLabel,
  }) async {
    if (isProUser || !RemoteCatalogService.requireAdForFreeUsers) {
      return true;
    }

    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _RewardedAdPlayerDialog(actionLabel: actionLabel),
    );

    return result == true;
  }
}

class _RewardedAdPlayerDialog extends StatefulWidget {
  final String actionLabel;
  const _RewardedAdPlayerDialog({required this.actionLabel});

  @override
  State<_RewardedAdPlayerDialog> createState() =>
      _RewardedAdPlayerDialogState();
}

class _RewardedAdPlayerDialogState extends State<_RewardedAdPlayerDialog> {
  late int _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = RemoteCatalogService.adDurationSeconds.clamp(3, 15);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        Navigator.pop(context, true); // Reward granted!
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.bgCardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'SPONSORED AD',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.neonPink.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.neonPink),
                  ),
                  child: Text(
                    'Reward in ${_secondsLeft}s',
                    style: const TextStyle(
                      color: AppTheme.neonPink,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1B4B), Color(0xFF4C1D95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                children: [
                  const Icon(Icons.auto_awesome, color: AppTheme.goldAccent, size: 42),
                  const SizedBox(height: 10),
                  Text(
                    'Unlocking ${widget.actionLabel}...',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '97.8% of users achieved 4K studio results with AI Enhancer Pro.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  _timer?.cancel();
                  Navigator.pop(context, false);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PaywallScreen(isFromLogin: false),
                    ),
                  );
                },
                icon: const Icon(Icons.diamond_rounded, color: AppTheme.neonPink, size: 18),
                label: const Text(
                  'Skip Ads • Go PRO',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                _timer?.cancel();
                Navigator.pop(context, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
