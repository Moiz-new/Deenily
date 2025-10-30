import 'dart:convert';
import 'package:deenily/Core/Constant/api_constant.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../Core/utils/logger_utils.dart';
import '../../models/albums_model.dart';

class ApiClient {
  /// Fetch all albums from the API, with LoggerUtil logging
  Future<AlbumsResponse> getAlbums() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.getalbums);
    LoggerUtil.info('GET $url', tag: 'ApiClient');
    try {
      final response = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },);

      LoggerUtil.info('Response: ${response.statusCode} ${response.body}', tag: 'ApiClient',);

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return AlbumsResponse.fromJson(body as Map<String, dynamic>);
      } else {
        LoggerUtil.error('Failed with status ${response.statusCode}: ${response.body}', tag: 'ApiClient',);
        throw Exception(
          'Failed to load albums: ${response.statusCode} ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      LoggerUtil.error('Exception: $e', tag: 'ApiClient');
      rethrow;
    }
  }
}
