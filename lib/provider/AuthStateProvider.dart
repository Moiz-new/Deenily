import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../modules/setting/service/setting_api_service.dart';
import 'PlayerStateProvider.dart';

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

  // Getters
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

  // Setters for internal use
  set jwtToken(String value) {
    _jwtToken = value;
  }

  set authMethod(AuthMethod value) {
    _authMethod = value;
  }

  Future<void> init() async {
    await _loadFromPrefs();
    _startSplashTimer();
  }

  void _startSplashTimer() {
    _splashTimer?.cancel();
    _splashTimer = Timer(const Duration(seconds: 2), () {
      _showSplash = false;
      notifyListeners();
    });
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

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _languageSelected = prefs.getBool('languageSelected') ?? false;
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _onboardingCompleted = prefs.getBool('onboardingCompleted') ?? false;
    _jwtToken = prefs.getString('jwtToken') ?? '';

    final authString = prefs.getString('authMethod') ?? 'none';
    _authMethod = AuthMethod.values.firstWhere(
          (m) => m.toString() == 'AuthMethod.$authString',
      orElse: () => AuthMethod.none,
    );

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

  // LOGOUT METHOD - Updated to stop player and clear all data
  Future<void> logout(BuildContext context) async {
    try {
      // Stop the audio player
      final playerState = context.read<PlayerStateProvider>();
      await playerState.playerServicee.audioPlayer.stop();
      await playerState.playerServicee.audioPlayer.setAudioSource(
        ConcatenatingAudioSource(children: []),
      );

      // Clear local state
      _jwtToken = '';
      _isLoggedIn = false;
      _authMethod = AuthMethod.none;
      _phoneNumber = '';
      _userid = '';

      // Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Sign out from Firebase and Google
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn().signOut();

      // Notify listeners
      notifyListeners();
    } catch (e) {
      debugPrint('Error during logout: $e');
      rethrow;
    }
  }

  Future<bool> deleteAccount(BuildContext context) async {
    if (_jwtToken.isEmpty) return false;

    _deletingAccount = true;
    notifyListeners();

    bool success = false;
    try {
      success = await SettingApiService.deleteAccount(_jwtToken);
      if (success) {
        await logout(context);
      }
    } catch (e, stackTrace) {
      debugPrint('Error deleting account: $e\n$stackTrace');
    } finally {
      _deletingAccount = false;
      notifyListeners();
    }

    return success;
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }
}