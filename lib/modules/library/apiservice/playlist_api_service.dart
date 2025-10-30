import 'dart:convert';
import 'dart:developer' as LoggerUtils;
import 'package:http/http.dart' as http;

import '../../../Core/Constant/api_constant.dart';
import '../../../Core/utils/logger_utils.dart';
import '../../../models/albums_model.dart';
import '../../../models/userplaylist_model.dart';
import '../model/userplaylist_model.dart';

class PlaylistService {
  /// Create a new playlist
  static Future<UserPlaylist?> createPlaylist({
    required String name,
    required String token,
  }) async
  {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.createPlaylist);
    final body = json.encode({'name': name});

    LoggerUtils.log('[PlaylistService] Request body: $body');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );

      LoggerUtils.log('[PlaylistService] Status code: ${response.statusCode}');
      LoggerUtils.log('[PlaylistService] Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> jsonMap = json.decode(response.body);
        final Map<String, dynamic> data = jsonMap['data'];

        // Convert to UserPlaylist model
        final playlist = UserPlaylist(
          id: data['_id'] as String,
          name: data['name'] as String,
          createdBy: data['createdBy'] as String? ?? '',
          createdAt: data['createdAt'] as String? ?? '',
        );

        LoggerUtils.log(
          '[PlaylistService] Playlist created successfully: '
              'id=${playlist.id}, name=${playlist.name}',
        );

        return playlist;
      } else {
        LoggerUtils.log(
          '[PlaylistService] Failed to create playlist: ${response.statusCode}',
        );
        return null;
      }
    } catch (e, stack) {
      LoggerUtils.log('[PlaylistService] Error: $e\n$stack');
      return null;
    }
  }

  /// Fetch all playlists for  user
  static Future<List<UserPlaylist>> fetchUserPlaylists(
      {
    required String token,
  }) async
  {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.userPlaylist);

    LoggerUtils.log('[PlaylistService] Fetching user playlists');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      LoggerUtils.log('[PlaylistService] Status code: ${response.statusCode}');
      LoggerUtils.log('[PlaylistService] Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final list = (data['data'] as List)
            .map((e) => UserPlaylist.fromJson(e))
            .toList();

        LoggerUtils.log('[PlaylistService] Fetched ${list.length} playlists successfully');
        return list;
      } else {
        LoggerUtils.log('[PlaylistService] Failed to fetch playlists: ${response.statusCode}');
        return [];
      }
    } catch (e, stack) {
      LoggerUtils.log('[PlaylistService] Error fetching playlists: $e\n$stack');
      return [];
    }
  }


  /// Delete a playlist by  ID
  static Future<bool> deletePlaylist({
    required String playlistId,
    required String token,
  }) async
  {
    final url = Uri.parse('${ApiConstant.baseUrl +ApiConstant.deletePlaylist}$playlistId');


    LoggerUtils.log('[PlaylistService] DELETE Playlist URL: $url');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      LoggerUtils.log(
          '[PlaylistService] DELETE Status code: ${response.statusCode}');
      LoggerUtils.log('[PlaylistService] DELETE Response body: ${response.body}');

      if (response.statusCode == 200) {
        LoggerUtils.log('[PlaylistService] Playlist deleted successfully');
        return true;
      } else {
        LoggerUtils.log('[PlaylistService] Failed to delete playlist');
        return false;
      }
    } catch (e, stack) {
      LoggerUtils.log('[PlaylistService] Error deleting playlist: $e\n$stack');
      return false;
    }
  }


  /// Add song to play list
  static Future<bool> addSongsToPlaylist({
    required String playlistId,
    required List<String> songIds,
    required String token, // JWT token for auth
  }) async {
    final url = Uri.parse('${ApiConstant.baseUrl}playlist/$playlistId/songs');

    LoggerUtils.log('[PlaylistApiService] Adding songs: $songIds to playlist $playlistId');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'songs': songIds.join(','), // comma separated string
        }),

      );

      LoggerUtils.log('[PlaylistApiService] Status code: ${response.statusCode}');
      LoggerUtils.log('[PlaylistApiService] Response body: ${response.body}');

      // Return true if success
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e, stack) {
      LoggerUtils.log('[PlaylistApiService] Error adding songs: $e\n$stack');
      return false;
    }
  }


  static Future<PlaylistSongsResponse> getPlaylistSongs({
    required String playlistId,
    required String token,
  }) async {
    final url = Uri.parse(ApiConstant.baseUrl + 'playlist/$playlistId');
    LoggerUtil.info('GET $url', tag: 'ApiClient');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // token header
        },
      );

      LoggerUtil.info(
        'Response: ${response.statusCode} ${response.body}',
        tag: 'User Playlist song',
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return PlaylistSongsResponse.fromJson(body as Map<String, dynamic>);
      } else {
        LoggerUtil.error(
          'Failed with status ${response.statusCode}: ${response.body}',
          tag: 'User Playlist song',
        );
        throw Exception(
          'Failed to load playlist songs: ${response.statusCode} ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      LoggerUtil.error('Exception: $e', tag: 'User Playlist song');
      rethrow;
    }
  }




  /// Delete a specific song from a playlist
  static Future<bool> deletePlaylistSong({
    required String token,
    required String playlistId,
    required String songId,
  }) async {
    final url = Uri.parse(
        '${ApiConstant.baseUrl}playlist/$playlistId/songs/$songId');

    LoggerUtil.info('DELETE $url', tag: 'PlaylistApiService');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      LoggerUtil.info(
          'Response [${response.statusCode}]: ${response.body}',
          tag: 'PlaylistApiService');

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Deleted successfully
        return true;
      } else {
        LoggerUtil.error(
            'Failed to delete song. Status code: ${response.statusCode}',
            tag: 'PlaylistApiService');
        return false;
      }
    } catch (e, stackTrace) {
      LoggerUtil.error('Exception: $e', tag: 'PlaylistApiService');
      LoggerUtil.error('StackTrace: $stackTrace', tag: 'PlaylistApiService');
      return false;
    }
  }




}
