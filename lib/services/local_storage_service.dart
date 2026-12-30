import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_constants.dart';
import '../models/creation_item.dart';
import '../models/user_model.dart';

class LocalStorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('LocalStorageService not initialized');
    }
    return _prefs!;
  }

  // Session Management
  static bool isLoggedIn() => prefs.getBool(AppConstants.keyUserLoggedIn) ?? false;

  static Future<void> setLoggedIn(bool value) async {
    await prefs.setBool(AppConstants.keyUserLoggedIn, value);
  }

  static String getUserName() => prefs.getString(AppConstants.keyUserName) ?? 'Creator';

  static Future<void> setUserName(String name) async {
    await prefs.setString(AppConstants.keyUserName, name);
  }

  static String getUserEmail() => prefs.getString(AppConstants.keyUserEmail) ?? '';

  static Future<void> setUserEmail(String email) async {
    await prefs.setString(AppConstants.keyUserEmail, email);
  }

  // Pro Subscription Status
  static bool isProUser() => prefs.getBool(AppConstants.keyIsProUser) ?? false;

  static Future<void> setProUser(bool value, {String planType = 'Free'}) async {
    await prefs.setBool(AppConstants.keyIsProUser, value);
    await prefs.setString(AppConstants.keyProPlanType, planType);
  }

  static String getProPlanType() => prefs.getString(AppConstants.keyProPlanType) ?? 'Free';

  // Razorpay Key Management (Admin Panel)
  static String getRazorpayKey() {
    final saved = prefs.getString(AppConstants.keyRazorpayLiveKey);
    if (saved == null || saved.trim().isEmpty) {
      return AppConstants.defaultRazorpayKey;
    }
    return saved.trim();
  }

  static Future<void> saveRazorpayKey(String newKey) async {
    await prefs.setString(AppConstants.keyRazorpayLiveKey, newKey.trim());
  }

  // Daily Free Edit Counter
  static int getTodayEditCount() {
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final savedDate = prefs.getString(AppConstants.keyLastEditDate) ?? '';
    if (savedDate != todayStr) {
      prefs.setString(AppConstants.keyLastEditDate, todayStr);
      prefs.setInt(AppConstants.keyDailyEditCount, 0);
      return 0;
    }
    return prefs.getInt(AppConstants.keyDailyEditCount) ?? 0;
  }

  static Future<void> incrementTodayEditCount() async {
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final current = getTodayEditCount();
    await prefs.setString(AppConstants.keyLastEditDate, todayStr);
    await prefs.setInt(AppConstants.keyDailyEditCount, current + 1);
  }

  // Registered Local Users
  static List<UserModel> getRegisteredUsers() {
    final raw = prefs.getString(AppConstants.keySavedUsersJson);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = json.decode(raw) as List<dynamic>;
    return decoded.map((e) => UserModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<void> saveRegisteredUser(UserModel user) async {
    final users = getRegisteredUsers();
    users.removeWhere((u) => u.emailOrPhone.toLowerCase() == user.emailOrPhone.toLowerCase());
    users.add(user);
    final encoded = json.encode(users.map((u) => u.toMap()).toList());
    await prefs.setString(AppConstants.keySavedUsersJson, encoded);
  }

  // Creations History
  static List<CreationItem> getCreations() {
    final raw = prefs.getString(AppConstants.keyCreationsJson);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = json.decode(raw) as List<dynamic>;
    return decoded.map((e) => CreationItem.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<void> addCreation(CreationItem item) async {
    final list = getCreations();
    list.insert(0, item);
    final encoded = json.encode(list.map((c) => c.toMap()).toList());
    await prefs.setString(AppConstants.keyCreationsJson, encoded);
  }

  static Future<void> deleteCreation(String id) async {
    final list = getCreations();
    list.removeWhere((c) => c.id == id);
    final encoded = json.encode(list.map((c) => c.toMap()).toList());
    await prefs.setString(AppConstants.keyCreationsJson, encoded);
  }
}
