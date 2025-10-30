import 'dart:convert';
import 'package:deenily/Core/Constant/api_constant.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../Core/utils/logger_utils.dart';
import '../../models/tranding_songs_model.dart';

class TrendingApiService {
  /// Fetch trending songs
  static Future<TrandingSongsModel?> fetchTrendingSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.trandingSongs);

    LoggerUtil.info(
      'Fetching trending songs from $url',
      tag: 'Trending Songs Api',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      LoggerUtil.info(
        'Response Status: ${response.statusCode}',
        tag: 'Trending Songs Api',
      );
      LoggerUtil.info(
        'Response Body: ${response.body}',
        tag: 'Trending Songs Api',
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return TrandingSongsModel.fromJson(jsonData);
      } else {
        LoggerUtil.error(
          'Failed to fetch trending songs: ${response.statusCode}',
          tag: 'TrandingSongsModel',
        );
        return null;
      }
    } catch (e, st) {
      LoggerUtil.error(
        'Error fetching trending songs: $e\n$st',
        tag: 'TrandingSongsModel',
      );
      return null;
    }
  }
}
