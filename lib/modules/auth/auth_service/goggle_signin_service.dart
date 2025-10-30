import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static const String baseUrl = 'https://api.deenily.com/api';

  // Platform-specific client IDs
  static const String webClientId =
      '336102473643-4o4ng9m6db0j90ji2990la19cfbgiimi.apps.googleusercontent.com';

  late final GoogleSignIn _googleSignIn;

  AuthService() {
    _googleSignIn = _initializeGoogleSignIn();
  }

  /// Initialize GoogleSignIn with platform-specific configuration
  GoogleSignIn _initializeGoogleSignIn() {
    String? serverClientId;
    String? clientId;

    if (kIsWeb) {
      // Web platform
      print("🌐 Platform: Web");
      clientId = webClientId;
      serverClientId = null; // Not needed for web
    } else if (Platform.isAndroid) {
      // Android platform
      print("🤖 Platform: Android");
      serverClientId = webClientId; // Web client ID used as server client ID
      clientId = null; // Android uses the one from google-services.json
    } else {
      print("⚠️ Platform: Unknown");
      serverClientId = webClientId;
    }

    print("🔑 Client ID: ${clientId ?? 'From config file'}");
    print("🔑 Server Client ID: ${serverClientId ?? 'Not set'}");

    return GoogleSignIn(
      scopes: ['email', 'profile'],
      serverClientId: serverClientId,
      clientId: clientId,
    );
  }

  /// Get current platform as string
  String getPlatform() {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'unknown';
  }

  /// Decode JWT token (Firebase ID Token)
  Map<String, dynamic> _decodeToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw Exception('Invalid token format');
      }

      // Decode the payload (second part of JWT)
      final payload = parts[1];
      // Add padding if needed
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));

      return jsonDecode(decoded) as Map<String, dynamic>;
    } catch (e) {
      print('❌ Error decoding token: $e');
      rethrow;
    }
  }

  /// Save user data to backend API
  Future<Map<String, dynamic>> _saveUserToBackend(User user) async {
    try {
      print("🌐 Saving user to backend API...");

      final url = Uri.parse('$baseUrl/google/save-google-user');

      final body = {
        'uid': user.uid,
        'displayName': user.displayName,
        'email': user.email,
        'emailVerified': user.emailVerified,
        'photoURL': user.photoURL,
        'provider': 'google',
        'platform': getPlatform(), // Add platform info
        'lastSignIn': DateTime.now().toUtc().toIso8601String(),
        'phoneNumber': user.phoneNumber,
      };

      print("📤 Request Body: ${jsonEncode(body)}");

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      print("📥 Response Status: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ User saved to backend successfully");
        return {
          'success': true,
          'data': data,
          'token': data['token'],
          'userData': data['user'],
        };
      } else {
        print("❌ Backend API error: ${data['message']}");
        return {
          'success': false,
          'error': data['message'] ?? 'Failed to save user',
        };
      }
    } catch (e) {
      print("❌ Error calling backend API: $e");
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  /// Save token to SharedPreferences
  Future<void> _saveTokenToPrefs(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      print("✅ Token saved to SharedPreferences");
    } catch (e) {
      print("❌ Error saving token to SharedPreferences: $e");
    }
  }

  /// Sign in with Google and save to backend
  // Add this method to your AuthService class for better diagnostics

  /// Enhanced Google Sign-In with detailed error logging
  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      print("🔵 Starting Google Sign-In on ${getPlatform()}...");

      // Log build type
      print("🔍 Build Mode: ${kDebugMode ? 'DEBUG' : 'RELEASE'}");

      // Step 1: Trigger Google Sign-In UI
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print("❌ User cancelled Google Sign-In");
        return {'success': false, 'message': 'Sign-In cancelled'};
      }

      print("✅ Google user selected: ${googleUser.email}");

      // Step 2: Obtain Google authentication tokens
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final String? idToken = googleAuth.idToken;
      final String? accessToken = googleAuth.accessToken;

      // Step 2a: Validate tokens with detailed logging
      if (idToken == null || accessToken == null) {
        print("❌ Google Auth tokens are null!");
        print("   ID Token: ${idToken ?? 'null'}");
        print("   Access Token: ${accessToken ?? 'null'}");
        print("   Platform: ${getPlatform()}");
        print("   Build Mode: ${kDebugMode ? 'DEBUG' : 'RELEASE'}");
        print("   ⚠️ This usually means SHA-1 certificate mismatch!");

        await _googleSignIn.signOut();
        return {
          'success': false,
          'message':
              'Authentication tokens error. Please ensure SHA-1 certificate is configured for ${kDebugMode ? 'debug' : 'release'} build.',
        };
      }

      print('✅ Google tokens obtained');

      // Rest of your existing code...
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;

      if (user == null) {
        print("❌ Firebase sign-in failed - no user returned");
        await _googleSignIn.signOut();
        return {'success': false, 'message': 'Firebase authentication failed'};
      }

      print("✅ Firebase user authenticated");
      print("👤 User ID: ${user.uid}");
      print("📧 User Email: ${user.email}");

      final String? firebaseIdToken = await user.getIdToken(true);

      if (firebaseIdToken == null) {
        print("❌ Firebase ID token is null!");
        await signOut();
        return {'success': false, 'message': 'Failed to get Firebase token'};
      }

      print("🔓 Decoding Firebase ID token...");
      final Map<String, dynamic> decodedToken = _decodeToken(firebaseIdToken);

      print("📋 Decoded Token Data:");
      print("  • Email: ${decodedToken['email']}");
      print("  • Name: ${decodedToken['name']}");

      final backendResult = await _saveUserToBackend(user);

      if (!backendResult['success']) {
        print("⚠️ Backend save failed, but Firebase auth succeeded");
        return {
          'success': false,
          'message': backendResult['error'] ?? 'Failed to save user to backend',
        };
      }

      final backendToken = backendResult['token'] as String?;
      if (backendToken != null && backendToken.isNotEmpty) {
        await _saveTokenToPrefs(backendToken);
      }

      print("✅ Authentication successful!");

      return {
        'success': true,
        'user': user,
        'firebaseToken': firebaseIdToken,
        'token': backendToken,
        'userData': backendResult['userData'],
        'decodedToken': decodedToken,
        'backendData': backendResult['data'],
        'platform': getPlatform(),
        'message': 'Authentication successful',
      };
    } on PlatformException catch (e) {
      print('❌ Platform Exception Details:');
      print('Code: ${e.code}');
      print('Message: ${e.message}');
      print('Platform: ${getPlatform()}');
      print('Build Mode: ${kDebugMode ? 'DEBUG' : 'RELEASE'}');

      await _googleSignIn.signOut();

      String errorMessage;
      if (e.code == '10' || e.code == 'sign_in_failed') {
        errorMessage =
            'Google Sign-In configuration error.\n'
            'Platform: ${getPlatform()}\n'
            'Build: ${kDebugMode ? 'Debug' : 'Release'}\n'
            'Please verify:\n'
            '1. SHA-1 certificate fingerprint for ${kDebugMode ? 'DEBUG' : 'RELEASE (Play Store)'} is added in Firebase Console\n'
            '2. google-services.json is up to date (re-download after adding SHA-1)\n'
            '3. Package name matches in all configurations\n'
            '4. For Play Store: Add SHA-1 from Play Console → App Integrity';
      } else if (e.code == 'network_error') {
        errorMessage = 'Network error. Please check your connection.';
      } else if (e.code == 'sign_in_canceled') {
        errorMessage = 'Sign-in was cancelled.';
      } else {
        errorMessage = 'Sign-In failed. Please try again.';
      }

      return {'success': false, 'message': errorMessage};
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      await _googleSignIn.signOut();
      return {'success': false, 'message': _getFirebaseErrorMessage(e.code)};
    } catch (e, stack) {
      print('❌ Unexpected Error: $e');
      print('Stack trace: $stack');
      await signOut();
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
      };
    }
  }

  // Add this import at the top if not already present:
  // import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
  /// Get user-friendly error messages for Firebase Auth errors
  String _getFirebaseErrorMessage(String code) {
    switch (code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with the same email address.';
      case 'invalid-credential':
        return 'Invalid credentials. Please try again.';
      case 'operation-not-allowed':
        return 'Google sign-in is not enabled. Please contact support.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Invalid password. Please try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  /// Sign out from both Firebase and Google
  Future<void> signOut() async {
    try {
      print("🔵 Signing out user...");
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);

      // Clear token from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');

      print("✅ User signed out successfully");
    } catch (e) {
      print("❌ Sign out error: $e");
      try {
        await _auth.signOut();
      } catch (_) {}
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
    }
  }

  /// Get currently authenticated Firebase user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Check if user is currently signed in
  bool isSignedIn() {
    return _auth.currentUser != null;
  }

  /// Get current user's Firebase ID token
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        print("❌ No user is currently signed in");
        return null;
      }
      return await user.getIdToken(forceRefresh);
    } catch (e) {
      print("❌ Error getting ID token: $e");
      return null;
    }
  }

  /// Get token from SharedPreferences
  Future<String?> getStoredToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    } catch (e) {
      print("❌ Error getting stored token: $e");
      return null;
    }
  }

  /// Listen to authentication state changes
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }
}
