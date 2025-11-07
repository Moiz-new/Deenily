import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';


import '../../screens/language_choose_screen.dart';
import '../main.dart'; // ✅ import this

class DeleteAccountProvider with ChangeNotifier {
  final DeleteAccountService _service = DeleteAccountService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> deleteAccount(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    final result = await _service.deleteAccount();

    _isLoading = false;
    notifyListeners();

    if (result) {
      await playerService.stopAndDisposeCompletely();

      // ✅ Clear saved session
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // ✅ Navigate and clear all previous routes
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LanguageChooseScreen()),
            (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete account')),
      );
    }
  }
}







class DeleteAccountService {
  static const String _baseUrl = "https://api.deenily.com/api/auth/deleteaccount";

  Future<bool> deleteAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    try {
      final response = await http.delete(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // if your API requires token
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Account deleted: $data');
        return true;
      } else {
        print('Failed to delete account: ${response.statusCode}');
        print(response.body);
        return false;
      }
    } catch (e) {
      print('Error deleting account: $e');
      return false;
    }
  }
}
