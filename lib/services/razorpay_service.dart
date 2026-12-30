import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../config/app_constants.dart';
import 'local_storage_service.dart';

class RazorpayService {
  late Razorpay _razorpay;
  VoidCallback? _onSuccessCallback;
  Function(String)? _onErrorCallback;

  void init({
    required VoidCallback onSuccess,
    required Function(String errorMessage) onError,
  }) {
    _onSuccessCallback = onSuccess;
    _onErrorCallback = onError;
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openCheckout({
    required bool isYearly,
    required String userName,
    required String userContact,
  }) {
    final activeKey = LocalStorageService.getRazorpayKey();
    final amount = isYearly
        ? AppConstants.yearlyPlanAmountInPaise
        : AppConstants.monthlyPlanAmountInPaise;
    final planName = isYearly ? 'Yearly Pro Plan (₹999/yr)' : 'Monthly Pro Plan (₹99/mo)';

    final contactTrimmed = userContact.trim();
    final isPhone = RegExp(r'^[0-9+]{10,14}$').hasMatch(contactTrimmed);

    final options = {
      'key': activeKey,
      'amount': amount,
      'currency': AppConstants.currencyCode,
      'name': AppConstants.appName,
      'description': planName,
      'prefill': {
        'name': userName,
        'contact': isPhone ? contactTrimmed : '9876543210',
        'email': !isPhone && contactTrimmed.contains('@')
            ? contactTrimmed
            : 'creator@aiphotoenhancer.app',
      },
      'theme': {
        'color': '#8B5CF6',
      },
      'method': {
        'upi': true,
        'card': true,
        'netbanking': true,
        'wallet': true,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      _onErrorCallback?.call('Unable to launch payment gateway: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _onSuccessCallback?.call();
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    final msg = response.message ?? 'Payment cancelled or failed.';
    _onErrorCallback?.call(msg);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External wallet selected: ${response.walletName}');
  }

  void dispose() {
    _razorpay.clear();
  }
}
