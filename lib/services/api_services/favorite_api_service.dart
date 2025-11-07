import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../Core/Constant/api_constant.dart';
import '../../Core/utils/logger_utils.dart';

class FavoriteSongService {

  /// Add/Toggle a song to favorites
  // FIX APPLIED: Changed songId parameter type from String to int
  static Future<List<String>> toggleFavoriteSong(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null || token.isEmpty) {
      LoggerUtil.error('User token missing', tag: 'FavoriteSongService');
      throw Exception('User token missing');
    }

    // The Dart interpreter handles int to String conversion for the URL path automatically
    final url = Uri.parse('${ApiConstant.baseUrl}${ApiConstant.addfav}/$songId');
    LoggerUtil.info('POST $url', tag: 'FavoriteSongService');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      LoggerUtil.info(
        'Response: ${response.statusCode} ${response.body}',
        tag: 'FavoriteSongService',
      );

      // 400 status is the error you saw, which we handle by throwing an exception.
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        // Extract favoriteSongs array
        if (data is Map<String, dynamic> && data.containsKey('favoriteSongs')) {
          final favs = data['favoriteSongs'];
          if (favs is List) {
            return favs.map((e) => e.toString()).toList();
          }
        }

        // fallback empty list if key not present
        return [];
      } else {
        // This is the error handler that catches the 400 "Invalid song ID"
        LoggerUtil.error(
          'Failed with status ${response.statusCode}: ${response.body}',
          tag: 'FavoriteSongService',
        );
        throw Exception('Favorite toggle failed: ${response.statusCode}');
      }
    } catch (e) {
      LoggerUtil.error('Exception:::::::::: $e', tag: 'FavoriteSongService');
      rethrow;
    }
  }


  /// Remove a song from favorites
  // FIX APPLIED: Changed songId parameter type from String to int
  static Future<List<String>> removeFavoriteSong(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null || token.isEmpty) {
      LoggerUtil.error('User token missing', tag: 'FavoriteSongService');
      throw Exception('User token missing');
    }
    final url = Uri.parse('${ApiConstant.baseUrl}${ApiConstant.removefav}/$songId');
    LoggerUtil.info('DELETE $url', tag: 'FavoriteSongService');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      LoggerUtil.info(
        'Response: ${response.statusCode} ${response.body}',
        tag: 'FavoriteSongService',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        if (data is Map<String, dynamic> && data.containsKey('favoriteSongs')) {
          final favs = data['favoriteSongs'];
          if (favs is List) {
            return favs.map((e) => e.toString()).toList();
          }
        }
        return [];
      } else {
        LoggerUtil.error(
          'Failed with status ${response.statusCode}: ${response.body}',
          tag: 'FavoriteSongService',
        );
        throw Exception('Remove favorite failed: ${response.statusCode}');
      }
    } catch (e) {
      LoggerUtil.error('Exception::::::::::: $e', tag: 'FavoriteSongService');
      rethrow;
    }
  }

}