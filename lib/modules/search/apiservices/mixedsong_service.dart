// mixed_song_service.dart
import 'dart:convert';
import 'package:deenily/Core/Constant/api_constant.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../Core/utils/logger_utils.dart';
import '../../../models/mixedsong_model.dart';


class MixedSongService {
  Future<MixedSongResponse?> fetchMixedSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.mixedsong);
    LoggerUtil.info('GET $url', tag: 'Mixed Songs');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      LoggerUtil.info(
        'Response: ${response.statusCode} ${response.body}',
        tag: 'Mixed Songs',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return MixedSongResponse.fromJson(data);
      } else {
        LoggerUtil.error(
          'Failed with status ${response.statusCode}: ${response.body}',
          tag: 'Mixed Songs',
        );
        print("Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Exception: $e");
      return null;
    }
  }
}
