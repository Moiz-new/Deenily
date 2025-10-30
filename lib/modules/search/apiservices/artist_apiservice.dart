import 'dart:convert';
import 'dart:developer' as LoggerUtils;
import 'dart:developer' as Logger;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Core/Constant/api_constant.dart';
import '../../../Core/utils/logger_utils.dart';
import '../../../models/artist_model.dart';

class ArtistService {
  /// Fetch all artists from the API
  static Future<ArtistsResponse?> fetchArtists() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.getartist);
    LoggerUtil.info('GET $url', tag: 'Fetch all Artist');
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
        tag: 'Fetch all Artist',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final artistsResponse = ArtistsResponse.fromJson(data);

        LoggerUtil.info('Response: ${artistsResponse.artists.length} ');

        return artistsResponse;
      } else {
        LoggerUtil.error('Error :${response.statusCode}');
        return null;
      }
    } catch (e, stack) {
      LoggerUtils.log('[ArtistService] Error: $e\n$stack');
      return null;
    }
  }

  ///Follow artist service
  static Future<bool> followArtist({
    required String artistId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    final url = Uri.parse(
      ApiConstant.baseUrl + ApiConstant.followArtist + '/$artistId',
    );

    LoggerUtil.info('GET $url', tag: 'Follow Artist');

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
        tag: 'Follow Artist',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        LoggerUtil.info(
          'FollowArtist Success,is_followed: ${data['is_followed']} ',
        );

        return data['is_followed'] ?? true;
      } else {
        final error = jsonDecode(response.body);
        LoggerUtil.error('FollowArtist Failed: ${error['message']}');
        throw Exception(error['message'] ?? 'Failed to follow/unfollow artist');
      }
    } catch (e) {
      Logger.log('Error in followArtist: $e');
      throw Exception('Error in followArtist: $e');
    }
  }

  /// Returns true if unfollow successful, false otherwise
  static Future<bool> unfollowArtist({
    required String artistId,

  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    final url = Uri.parse(
      ApiConstant.baseUrl + ApiConstant.unFollowArtist + '/$artistId',
    );

    LoggerUtil.info('DELETE $url', tag: 'Follow Artist');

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
        tag: 'Follow Artist',
      );

      if (response.statusCode == 200) {
        // You can optionally check response.body for success message
        return true;
      } else {
        return false;
      }
    } catch (e) {
      LoggerUtil.error('Error unfollowing artist: $e', tag: 'Follow Artist');
      return false;
    }
  }

  /// Fetch user following list
  static Future<dynamic> getUserFollowing({required String token}) async {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.userFollowing);
    LoggerUtil.info("GET $url", tag: "Artist Following List");

    try {
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );
      LoggerUtil.info(
        "Response [${response.statusCode}]: ${response.body}",
        tag: "Artist Following List",
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data; // You can map this to a model if you want
      } else {
        LoggerUtil.error(
          "Failed to fetch following users. Status: ${response.statusCode}, Body: ${response.body}",
          tag: "Artist Following List",
        );
        return null;
      }
    } catch (e, stack) {
      LoggerUtil.error(
        "Error in getUserFollowing: $e",
        tag: "Artist Following List",
      );
      LoggerUtil.error(stack.toString(), tag: "Artist Following List");
      return null;
    }
  }

  /// Fetch artist details with songs
  static Future<dynamic> getArtistDetails({
    required String artistId,
    required String token,
  }) async {
    print(artistId);
    final url = Uri.parse(
      '${ApiConstant.baseUrl}user/following/$artistId',
    );
    LoggerUtil.info("GET $url", tag: "Artist Details");

    try {
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      LoggerUtil.info(
        "Response [${response.statusCode}]: ${response.body}",
        tag: "Artist Details",
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        LoggerUtil.error(
          "Failed to fetch artist details. Status: ${response.statusCode}, Body: ${response.body}",
          tag: "Artist Details",
        );
        return null;
      }
    } catch (e, stack) {
      LoggerUtil.error(
        "Error in getArtistDetails: $e",
        tag: "Artist Details",
      );
      LoggerUtil.error(stack.toString(), tag: "Artist Details");
      return null;
    }
  }
}