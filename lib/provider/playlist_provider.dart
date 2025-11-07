import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/foundation.dart';
import '../models/userplaylist_model.dart';
import '../modules/library/apiservice/playlist_api_service.dart';
import '../modules/library/model/userplaylist_model.dart';
import 'app_state_provider.daet.dart';

class PlaylistProvider extends ChangeNotifier {
  /// Whether we are currently calling the API
  bool _creating = false;
  bool get creating => _creating;

  /// All playlists created in this session (with IDs)
  final List<UserPlaylist> _playlists = [];
  List<UserPlaylist> get playlists => List.unmodifiable(_playlists);

  /// Create a playlist and store it locally
  Future<UserPlaylist?> createPlaylist(
      String name,
      AuthStateProvider appState,
      ) async {
    final token = appState.jwtToken;
    if (token.isEmpty) {
      debugPrint('[PlaylistProvider] No token – user not logged in');
      return null;
    }

    _creating = true;
    notifyListeners();

    try {
      final UserPlaylist? playlist = await PlaylistService.createPlaylist(
        name: name,
        token: token,
      );

      if (playlist != null) {
        _playlists.add(playlist);
        notifyListeners();
      } else {
        debugPrint('[PlaylistProvider] Failed to create playlist');
      }

      return playlist;
    } finally {
      _creating = false;
      notifyListeners();
    }
  }

  /// Fetch all playlists of the logged-in user
  Future<void> fetchUserPlaylists(AuthStateProvider appState) async {
    final token = appState.jwtToken;
    if (token.isEmpty) {
      debugPrint('[PlaylistProvider] No token – user not logged in');
      return;
    }

    try {
      final List<UserPlaylist> list = await PlaylistService.fetchUserPlaylists(
        token: token,
      );

      _playlists
        ..clear()
        ..addAll(list);

      debugPrint('[PlaylistProvider] Loaded ${_playlists.length} playlists');
      notifyListeners();
    } catch (e) {
      debugPrint('[PlaylistProvider] Error fetching user playlists: $e');
    }
  }
  UserPlaylist? getPlaylistById(String id) {
    try {
      return _playlists.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }


  ///Delete Playlist
  Future<bool> deletePlaylist(String playlistId, AuthStateProvider appState) async {
    final token = appState.jwtToken;
    if (token.isEmpty) return false;

    final success = await PlaylistService.deletePlaylist(
      playlistId: playlistId,
      token: token,
    );

    if (success) {
      removePlaylist(playlistId);
    }

    return success;
  }




  /// Add selected songs to a playlist
  Future<bool> addSongsToPlaylist({
    required String playlistId,
    required List<String> songIds,
    required AuthStateProvider appState,
  }) async
  {
    final token = appState.jwtToken;
    if (token.isEmpty) return false;

    try {
      final success = await PlaylistService.addSongsToPlaylist(
        playlistId: playlistId,
        songIds: songIds,
        token: token,
      );

      if (success) {
        // Update local playlist object
        final playlistIndex =
        _playlists.indexWhere((p) => p.id == playlistId);
        if (playlistIndex != -1) {
          // You can optionally append new Song objects here if you have the selected Song list
          notifyListeners();
        }
      }

      return success;
    } catch (e) {
      debugPrint('[PlaylistProvider] Error adding songs: $e');
      return false;
    }
  }


  /// Whether songs are currently being loaded
  bool _loading = false;
  bool get loading => _loading;

  /// Currently loaded songs for the selected playlist
  List<UserSong > _songs = [];
  List<UserSong > get songs => List.unmodifiable(_songs);

  /// Fetch songs for a particular playlist
  Future<void> fetchPlaylistSongs({
    required String playlistId,
    required AuthStateProvider appState,
  }) async {
    final token = appState.jwtToken;
    if (token.isEmpty) {
      debugPrint('[PlaylistSongsProvider] No token – user not logged in');
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      final PlaylistSongsResponse response = await PlaylistService.getPlaylistSongs(
        playlistId: playlistId,
        token: token,
      );

      if (response.success) {
        _songs = response.data.songs;
        debugPrint(
            '[PlaylistSongsProvider] Loaded ${_songs.length} songs for playlist $playlistId');
      } else {
        debugPrint('[PlaylistSongsProvider] API returned success=false');
        _songs = [];
      }

      notifyListeners();
    } catch (e) {
      debugPrint('[PlaylistSongsProvider] Error fetching songs: $e');
      _songs = [];
      notifyListeners();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Clear currently loaded songs
  void clearSongs() {
    _songs = [];
    notifyListeners();
  }


  Future<bool> deleteSongFromPlaylist({
    required String playlistId,
    required String songId,
    required AuthStateProvider appState,
  }) async {
    final token = appState.jwtToken;
    if (token.isEmpty) return false;

    try {
      final success = await PlaylistService.deletePlaylistSong(
        playlistId: playlistId,
        songId: songId,
        token: token,
      );

      if (success) {

        _songs.removeWhere((s) => s.id == songId);
        notifyListeners();
      }

      return success;
    } catch (e) {
      debugPrint('[PlaylistProvider] Error deleting song: $e');
      return false;
    }
  }



  /// Remove a playlist locally after successful delete API call
  void removePlaylist(String id) {
    _playlists.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  /// Optional: preload playlists if you have a local list
  void setPlaylists(List<UserPlaylist> list) {
    _playlists
      ..clear()
      ..addAll(list);
    notifyListeners();
  }


}
