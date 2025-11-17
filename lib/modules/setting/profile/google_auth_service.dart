import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
  import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final String _saveUserUrl =
      'https://api.deenily.com/api/google/save-google-user';

  Future<String?> linkGoogleEmail(String token) async {
    try {
      // 🔹 Step 1: Google Sign-In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('❌ Google sign-in cancelled.');
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      // 🔹 Step 2: Sign in to Firebase (optional)
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        debugPrint('❌ Firebase user is null');
        return null;
      }

      // 🔹 Step 3: Prepare request body
      final body = {
        'uid': user.uid,
        'email': user.email ?? '',
        'name': user.displayName ?? '',
        'photoUrl': user.photoURL ?? '',
      };

      debugPrint('📤 Sending: ${jsonEncode(body)}');

      // 🔹 Step 4: Call your API with token
      final response = await http.post(
        Uri.parse(_saveUserUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add token for logged-in user
        },
        body: jsonEncode(body),
      );

      debugPrint('📥 Response (${response.statusCode}): ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['user'] != null) {
          final user = data['user'];

          // ✅ Save data locally for ProfileScreen
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_name', user['displayName'] ?? '');
          await prefs.setString('user_email', user['email'] ?? '');
          await prefs.setString('cover_image', user['photoURL'] ?? '');
          await prefs.setString('mobile_number', user['phoneNumber'] ?? '');
          await prefs.setBool('is_logged_in', true);

          debugPrint('✅ Saved Google user locally: ${user['displayName']}');

          return user['email']?.toString();
        }
        else {
          debugPrint('⚠️ Invalid response data');
        }
      } else {
        debugPrint('❌ Failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error linking Google account: $e');
    }
    return null;
  }
}
