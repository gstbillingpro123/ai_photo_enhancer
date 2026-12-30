class AppConstants {
  static const String appName = 'AI Photo Enhancer & BG Remover';
  static const String appShortName = 'AI Enhancer Pro';
  static const String appTagline = 'Studio-Grade AI Restoration & Cutouts';

  // Google Sign-In Client ID
  static const String googleWebClientId = '286958541306-05cik2r94b2c0e9f5o2eqd9b4g8sllh5.apps.googleusercontent.com';

  // Razorpay Pricing & Defaults
  static const String defaultRazorpayKey = 'rzp_test_1DP5mmOlF5G5ag';
  static const int monthlyPlanAmountInPaise = 9900; // ₹99
  static const int yearlyPlanAmountInPaise = 99900; // ₹999
  static const String monthlyPlanDisplayPrice = '₹99';
  static const String yearlyPlanDisplayPrice = '₹999';
  static const String currencyCode = 'INR';

  // Admin Control PIN
  static const String adminDefaultPin = '998877';

  // Free Plan Limits
  static const int freeDailyEditLimit = 3;
  static const String watermarkText = 'AI Photo Enhancer';

  // Local Storage Keys
  static const String keyUserLoggedIn = 'user_logged_in';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyIsProUser = 'is_pro_user';
  static const String keyProPlanType = 'pro_plan_type';
  static const String keyRazorpayLiveKey = 'razorpay_live_key';
  static const String keyDailyEditCount = 'daily_edit_count';
  static const String keyLastEditDate = 'last_edit_date';
  static const String keySavedUsersJson = 'saved_users_json';
  static const String keyCreationsJson = 'creations_history_json';
}
