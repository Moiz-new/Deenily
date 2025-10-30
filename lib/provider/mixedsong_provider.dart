import 'package:flutter/material.dart';
import '../models/mixedsong_model.dart';
import '../modules/search/apiservices/mixedsong_service.dart';

class MixedSongProvider with ChangeNotifier {
  final MixedSongService _service = MixedSongService();

  List<MixedSong> _mixedSongs = [];
  bool _isLoading = false;

  List<MixedSong> get mixedSongs => _mixedSongs;
  bool get isLoading => _isLoading;

  // Fetch mixed playlists from API
  Future<void> fetchMixedSongs() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _service.fetchMixedSongs();
      if (response != null && response.success) {
        _mixedSongs = response.mixed;
      } else {
        _mixedSongs = [];
      }
    } catch (e) {
      _mixedSongs = [];
      print("Error fetching mixed playlists: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get a playlist by its ID (for detail screen)
  MixedSong? getPlaylistById(String id) {
    try {
      return _mixedSongs.firstWhere((playlist) => playlist.id == id);
    } catch (e) {
      return null;
    }
  }
}
