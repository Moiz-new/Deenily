import 'dart:async';
import 'package:deenily/modules/auth/auth_service/number_signin_service.dart';
import 'package:deenily/modules/setting/service/setting_api_service.dart';
import 'package:deenily/services/api_services/LanguageService.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthMethod { none, google, phone }

class AuthStateProvider extends ChangeNotifier {
  bool _showSplash = true;
  bool _languageSelected = false;
  bool _isLoggedIn = false;
  AuthMethod _authMethod = AuthMethod.none;
  bool _onboardingCompleted = false;
  bool _loading = false;
  Timer? _splashTimer;
  String _phoneNumber = '';
  String _userid = '';
  String _jwtToken = '';
  bool _deletingAccount = false;

  // Profile-related fields
  String _name = '';
  String _email = '';
  String _coverImage = '';
  String _phone = '';

  final LanguageService languageService = LanguageService();
  final NumberAuth numberAuth = NumberAuth();

  bool get showSplash => _showSplash;

  bool get languageSelected => _languageSelected;

  bool get isLoggedIn => _isLoggedIn;

  AuthMethod get authMethod => _authMethod;

  bool get onboardingCompleted => _onboardingCompleted;

  bool get loading => _loading;

  String get phoneNumber => _phoneNumber;

  String get jwtToken => _jwtToken;

  String get userid => _userid;

  bool get deletingAccount => _deletingAccount;

  // Profile Getters
  String get name => _name;

  String get email => _email;

  String get coverImage => _coverImage;

  String get phone => _phone;

  // Setters
  set jwtToken(String value) {
    _jwtToken = value;
    notifyListeners();
  }

  set authMethod(AuthMethod value) {
    _authMethod = value;
    notifyListeners();
  }

  void finishSplash() {
    _splashTimer?.cancel();
    _showSplash = false;
    notifyListeners();
  }

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  Future<void> loadTokenFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _jwtToken = prefs.getString('jwtToken') ?? '';
  }

  Future<void> setJwtToken(String token) async {
    _jwtToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwtToken', token);
    notifyListeners();
  }

  Future<void> selectLanguage() async {
    _languageSelected = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('languageSelected', true);
    notifyListeners();
  }

  Future<void> loginWithGoogle() async {
    _isLoggedIn = true;
    _authMethod = AuthMethod.google;
    _onboardingCompleted = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('authMethod', 'google');
    await prefs.setBool('onboardingCompleted', false);
    notifyListeners();
  }

  Future<void> completePhoneOtp() async {
    _isLoggedIn = true;
    _authMethod = AuthMethod.phone;
    _onboardingCompleted = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('authMethod', 'phone');
    await prefs.setBool('onboardingCompleted', false);
    notifyListeners();
  }

  void setPhoneNumber(String number) {
    _phoneNumber = number;
    notifyListeners();
  }

  void setUserId(String id) {
    _userid = id;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingCompleted = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingCompleted', true);
    notifyListeners();
  }

  Future<bool> deleteAccount() async {
    if (_jwtToken.isEmpty) return false;

    _deletingAccount = true;
    notifyListeners();

    bool success = false;
    try {
      success = await SettingApiService.deleteAccount(_jwtToken);
      if (success) await logout();
    } catch (e) {
      debugPrint('Error deleting account: $e');
    }

    _deletingAccount = false;
    notifyListeners();
    return success;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.delayed(const Duration(seconds: 2));

    final token = prefs.getString('jwtToken');
    _languageSelected = prefs.containsKey('language_code');
    _onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;

    _isLoggedIn = token != null && token.isNotEmpty;
    _showSplash = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  bool showLinkEmail = false;
  bool showLinkPhone = false;

  void checkLoginMethod() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String? providerId =
        user.providerData.isNotEmpty
            ? user.providerData.first.providerId
            : null;

    if (providerId == 'phone') {
      showLinkEmail = true;
    } else if (providerId == 'password' || providerId == 'google.com') {
      showLinkPhone = true;
    }
    notifyListeners(); // if using Provider
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }
}
