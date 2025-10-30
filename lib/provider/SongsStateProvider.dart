import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:async';


// Services & models
import '../Core/services/player_servicee.dart';
import '../main.dart';
import '../models/albums_model.dart' as albumModel;
import '../models/now_playing_model.dart';
import '../models/songs_model.dart';
import '../modules/search/apiservices/artist_apiservice.dart';
import '../modules/setting/service/setting_api_service.dart';
import '../screens/ads_screen.dart';
import '../services/api_services/all_songs_apiservice.dart';
import '../services/api_services/allfav_songs_apiservices.dart';
import '../services/api_services/favorite_api_service.dart';
import '../models/artist_model.dart' as artistModel;
import '../models/dashboard_tagmodel.dart' as tagModel;
import '../models/tranding_songs_model.dart' as trandingModel;
import 'package:deenily/models/mixedsong_model.dart' as mixedModel;
import 'package:deenily/models/now_playing_model.dart' as userplaylistModel;

class SongsStateProvider extends ChangeNotifier {
  List<NowPlayingSong> _allSongsPlaylist = [];
  bool _allSongsLoading = false;
  String _jwtToken = '';
  PlayerServicee? _playerServicee; // Add this


  bool get allSongsLoading => _allSongsLoading;
  List<NowPlayingSong> get allSongs => _allSongsPlaylist;

  void setJwtToken(String token) {
    _jwtToken = token;
  }

  Future<void> fetchAllSongs() async {
    _allSongsLoading = true;
    notifyListeners();

    try {
      final songs = await fetchSongs();
      if (songs.isNotEmpty && songs.first is Song) {
        _allSongsPlaylist = songs.map((s) => NowPlayingSong.fromAllModel(s as Song)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching all songs: $e");
    } finally {
      _allSongsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshCurrentSongData() async {
    if (_playerServicee == null || _playerServicee!.getSongs.isEmpty) return;

    final currentIndex = _playerServicee!.audioPlayer.currentIndex ?? 0;
    final isPlaying = _playerServicee!.audioPlayer.playing;
    final currentPosition = _playerServicee!.audioPlayer.position;
    final currentSongId = _playerServicee!.getSongs[currentIndex].id;

    await compute(_fetchSongsInBackground, _jwtToken).then((songs) async {
      if (songs.isEmpty) return;

      _allSongsPlaylist = songs.map((s) => NowPlayingSong.fromAllModel(s)).toList();

      final newIndex = _allSongsPlaylist.indexWhere((song) => song.id == currentSongId);

      if (newIndex != -1) {
        await _playerServicee!.audioPlayer.seek(currentPosition);
        if (isPlaying) {
          await _playerServicee!.audioPlayer.play();
        }
      }

      notifyListeners();
    });
  }
  static Future<List<Song>> _fetchSongsInBackground(String token) async {
    try {
      return await fetchSongs();
    } catch (e) {
      debugPrint('Error fetching songs in background: $e');
      return [];
    }
  }
}