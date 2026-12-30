import 'package:flutter/foundation.dart';
import '../config/app_constants.dart';
import '../models/creation_item.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';

class AppStateProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _userName = 'Creator';
  String _userEmail = '';
  bool _isProUser = false;
  String _proPlanType = 'Free';
  int _todayEditCount = 0;
  String _selectedLanguage = 'English';
  List<CreationItem> _creations = [];

  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName;
  String get userEmail => _userEmail;
  bool get isProUser => _isProUser;
  String get proPlanType => _proPlanType;
  int get todayEditCount => _todayEditCount;
  String get selectedLanguage => _selectedLanguage;
  List<CreationItem> get creations => _creations;

  int get remainingFreeEdits {
    if (_isProUser) return 9999;
    final rem = AppConstants.freeDailyEditLimit - _todayEditCount;
    return rem < 0 ? 0 : rem;
  }

  bool get canPerformEdit => _isProUser || remainingFreeEdits > 0;

  Future<void> initializeApp() async {
    await LocalStorageService.init();
    _isLoggedIn = LocalStorageService.isLoggedIn();
    _userName = LocalStorageService.getUserName();
    _userEmail = LocalStorageService.getUserEmail();
    _isProUser = LocalStorageService.isProUser();
    _proPlanType = LocalStorageService.getProPlanType();
    _todayEditCount = LocalStorageService.getTodayEditCount();
    _creations = LocalStorageService.getCreations();
    notifyListeners();
  }

  void refreshUserSession() {
    _isLoggedIn = LocalStorageService.isLoggedIn();
    _userName = LocalStorageService.getUserName();
    _userEmail = LocalStorageService.getUserEmail();
    _isProUser = LocalStorageService.isProUser();
    _proPlanType = LocalStorageService.getProPlanType();
    _todayEditCount = LocalStorageService.getTodayEditCount();
    _creations = LocalStorageService.getCreations();
    notifyListeners();
  }

  Future<void> activateProSubscription(String planType) async {
    await LocalStorageService.setProUser(true, planType: planType);
    _isProUser = true;
    _proPlanType = planType;
    notifyListeners();
  }

  Future<void> recordCompletedEdit(CreationItem item) async {
    if (!_isProUser) {
      await LocalStorageService.incrementTodayEditCount();
      _todayEditCount = LocalStorageService.getTodayEditCount();
    }
    await LocalStorageService.addCreation(item);
    _creations = LocalStorageService.getCreations();
    notifyListeners();
  }

  Future<void> removeCreation(String id) async {
    await LocalStorageService.deleteCreation(id);
    _creations = LocalStorageService.getCreations();
    notifyListeners();
  }

  void setLanguage(String lang) {
    _selectedLanguage = lang;
    notifyListeners();
  }

  Future<void> logoutUser() async {
    await AuthService.logout();
    _isLoggedIn = false;
    notifyListeners();
  }
}
