import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../Core/Constant/api_constant.dart';
import '../../Core/utils/logger_utils.dart';
import '../../models/songs_model.dart';

class FavoriteSongsService {

  /// Fetch all favorite songs using the token provided by the provider
  static Future<List<Song>> getFavoriteSongs(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');

      final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.allfav);
      LoggerUtil.info('Fetching all favorite songs', tag: 'FavoriteSongsService');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      LoggerUtil.info('Response status: ${response.statusCode}', tag: 'FavoriteSongsService');
      LoggerUtil.debug('Response body: ${response.body}', tag: 'FavoriteSongsService');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        //  Use 'user' key from API response

        if (data['songs'] != null) {
          List<Song> songs = List<Song>.from(
            data['songs'].map((songJson) => Song.fromJson(songJson)),
          );
          LoggerUtil.info('Fetched ${songs.length} favorite songs', tag: 'FavoriteSongsService');
          return songs;
        } else {
          LoggerUtil.info('No favorite songs found', tag: 'FavoriteSongsService');
          return [];
        }
      } else {
        throw Exception('Failed to fetch favorite songs: ${response.statusCode}');
      }
    } catch (e) {
      LoggerUtil.error('Error fetching favorite songs: $e', tag: 'FavoriteSongsService');
      rethrow;
    }
  }

/// ALL fav songs
  static Future<List<Song>> fetchAllFavorites(String token) async {
    print("object2");


    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.allfav);

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print("wertyuiop");
    print(response.body);

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<dynamic> songsJson = decoded['songs'] ?? [];
      return songsJson.map((e) => Song.fromJson(e)).toList();
    } else {
      throw Exception(
          'Failed to load favorite songs. Status: ${response.statusCode}');
    }
  }

}
