import 'dart:convert';
import 'package:http/http.dart' as http;

class LanguageService {
  static const String baseUrl = 'https://api.deenily.com/api';

  Future<Map<String, dynamic>> updateLanguage({
    required String language,
    required String token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/user/language');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'language': language}),
      );

      final data = jsonDecode(response.body);

      print(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Language updated successfully',
          'user': data['user'],
        };
      } else {
        return {
          'success': false,
          'error': data['message'] ?? 'Failed to update language',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }
}
