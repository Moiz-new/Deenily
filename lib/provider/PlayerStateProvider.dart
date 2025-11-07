import 'dart:async';
import 'dart:io';
import 'package:deenily/models/dashboard_tagmodel.dart';
import 'package:deenily/models/userplaylist_model.dart';
import 'package:deenily/modules/auth/auth_service/number_signin_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deenily/models/user_following_artists_model.dart'
    as followingArtistModel;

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

import 'ads_provider.dart';

enum PlaylistSource {
  allSongs,
  album,
  artist,
  favorite,
  userPlaylist,
  tag,
  trending,
  mixedsong,
}

class PlayerStateProvider extends ChangeNotifier {
  final PlayerServicee _playerServicee = PlayerServicee();
  PlaylistSource _currentSource = PlaylistSource.allSongs;
  bool _showMiniPlayer = true;
  bool _isAdPlaying = false;

  // Playlists
  List<NowPlayingSong> _allSongsPlaylist = [];
  List<NowPlayingSong> _albumSongsPlaylist = [];
  List<NowPlayingSong> _artistSongsPlaylist = [];
  List<NowPlayingSong> _favoriteSongsPlaylist = [];
  List<NowPlayingSong> _userPlaylistSongs = [];
  List<NowPlayingSong> _tagSongsPlaylist = [];
  List<NowPlayingSong> _trendingSongsPlaylist = [];
  List<NowPlayingSong> _mixedSongsPlaylist = [];

  // Getters
  PlayerServicee get playerServicee => _playerServicee;

  PlaylistSource get currentSource => _currentSource;

  bool get showMiniPlayer => _showMiniPlayer;

  bool get isAdPlaying => _isAdPlaying;

  Stream<PlayerState> get playerStateStream =>
      _playerServicee.playerStateStream;

  Stream<Duration> get positionStream => _playerServicee.positionStream;

  Stream<Duration?> get durationStream => _playerServicee.durationStream;

  Stream<int?> get currentIndexStream => _playerServicee.currentIndexStream;

  NowPlayingSong? get currentNowPlaying => _playerServicee.currentSong;

  int get currentPlayingIndex => _playerServicee.currentIndex;

  List<NowPlayingSong> get allSongs => _allSongsPlaylist;

  List<NowPlayingSong> get userPlaylistSongs => _userPlaylistSongs;

  List<NowPlayingSong> get tagSongsPlaylist => _tagSongsPlaylist;

  List<NowPlayingSong> get trendingSongsPlaylist => _trendingSongsPlaylist;

  List<NowPlayingSong> get mixedSongsPlaylist => _mixedSongsPlaylist;

  PlayerStateProvider() {
    _setupPlayerAdCallback();
    _loadMiniPlayerFromPrefs();
  }

  void _setupPlayerAdCallback() {
    _playerServicee.onAdTrigger = () async {
      await _handleAdTrigger();
    };
  }

  Future<void> _handleAdTrigger() async {
    if (_isAdPlaying) return;

    _isAdPlaying = true;
    notifyListeners();

    try {
      await _playerServicee.pause();

      try {
        final ctx = navigatorKey.currentContext;
        if (ctx != null) {
          await Provider.of<AdProvider>(ctx, listen: false).fetchUserAd(ctx);
        }
      } catch (e) {
        debugPrint('Error fetching ad: $e');
      }

      final ctx = navigatorKey.currentContext;
      if (ctx != null) {
        await navigatorKey.currentState!.push(
          MaterialPageRoute(builder: (_) => const AdScreen()),
        );
      }

      await _playerServicee.next();
    } catch (e, st) {
      debugPrint('Error in _handleAdTrigger: $e\n$st');
      await _playerServicee.next();
    } finally {
      _isAdPlaying = false;
      notifyListeners();
    }
  }

  List<NowPlayingSong> getCurrentQueue() {
    switch (_currentSource) {
      case PlaylistSource.allSongs:
        return _allSongsPlaylist;
      case PlaylistSource.album:
        return _albumSongsPlaylist;
      case PlaylistSource.artist:
        return _artistSongsPlaylist;
      case PlaylistSource.favorite:
        return _favoriteSongsPlaylist;
      case PlaylistSource.userPlaylist:
        return _userPlaylistSongs;
      case PlaylistSource.tag:
        return _tagSongsPlaylist;
      case PlaylistSource.trending:
        return _trendingSongsPlaylist;
      case PlaylistSource.mixedsong:
        return _mixedSongsPlaylist;
    }
  }

  // Playlist setters
  // Replace ALL playlist setter methods in PlayerStateProvider.dart with these:

  Future<void> setAllSongsPlaylist(
    List<dynamic> songs, {
    int startIndex = 0,
  }) async {
    if (songs.isEmpty) return;

    if (songs.first is NowPlayingSong) {
      _allSongsPlaylist = List<NowPlayingSong>.from(songs);
    } else if (songs.first is Song) {
      _allSongsPlaylist =
          songs.map((s) => NowPlayingSong.fromAllModel(s as Song)).toList();
    }

    _currentSource = PlaylistSource.allSongs;
    await _playerServicee.setPlaylist(
      _allSongsPlaylist,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play using existing resume method
    notifyListeners();
  }

  Future<void> setAlbumPlaylist(
    List<albumModel.Song> songs, {
    int startIndex = 0,
  }) async {
    if (songs.isEmpty) return;

    _albumSongsPlaylist =
        songs.map((s) => NowPlayingSong.fromAlbumModel(s)).toList();
    _currentSource = PlaylistSource.album;
    await _playerServicee.setPlaylist(
      _albumSongsPlaylist,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play
    notifyListeners();
  }

  Future<void> setArtistPlaylist(
    List<artistModel.Song> songs, {
    int startIndex = 0,
  }) async {
    if (songs.isEmpty) return;

    _artistSongsPlaylist =
        songs.map((s) => NowPlayingSong.fromArtistModel(s)).toList();
    _currentSource = PlaylistSource.artist;
    await _playerServicee.setPlaylist(
      _artistSongsPlaylist,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play
    notifyListeners();
  }

  Future<void> setFollowingArtistPlaylist(
    List<followingArtistModel.Song> songs, {
    int startIndex = 0,
  }) async {
    if (songs.isEmpty) return;

    _artistSongsPlaylist =
        songs.map((s) => NowPlayingSong.fromuserPlaylist(s)).toList();
    _currentSource = PlaylistSource.artist;
    await _playerServicee.setPlaylist(
      _artistSongsPlaylist,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play
    notifyListeners();
  }

  Future<void> setFavoritePlaylist(
    List<Song> songs, {
    int startIndex = 0,
  }) async {
    if (songs.isEmpty) return;

    _favoriteSongsPlaylist =
        songs.map((s) => NowPlayingSong.fromAny(s)).toList();
    _currentSource = PlaylistSource.favorite;
    await _playerServicee.setPlaylist(
      _favoriteSongsPlaylist,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play
    notifyListeners();
  }

  Future<void> setTagPlaylist(
    List<tagModel.SongData> songs, {
    int startIndex = 0,
  }) async {
    if (songs.isEmpty) return;

    _tagSongsPlaylist =
        songs.map((s) => NowPlayingSong.fromTagModel(s)).toList();
    _currentSource = PlaylistSource.tag;
    await _playerServicee.setPlaylist(
      _tagSongsPlaylist,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play
    notifyListeners();
  }

  Future<void> setTrendingPlaylist(
    List<trandingModel.SongData> songs, {
    int startIndex = 0,
  }) async {
    if (songs.isEmpty) return;

    _trendingSongsPlaylist =
        songs.map((s) => NowPlayingSong.fromTrendingModel(s)).toList();
    _currentSource = PlaylistSource.trending;
    await _playerServicee.setPlaylist(
      _trendingSongsPlaylist,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play
    notifyListeners();
  }

  Future<void> setMixedSong(
    List<mixedModel.Song> songs, {
    int startIndex = 0,
  }) async {
    if (songs.isEmpty) return;

    _mixedSongsPlaylist =
        songs.map((s) => NowPlayingSong.fromMixedSong(s)).toList();
    _currentSource = PlaylistSource.mixedsong;
    await _playerServicee.setPlaylist(
      _mixedSongsPlaylist,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play
    notifyListeners();
  }

  // Audio controls
  Future<void> playSong(int index) async {
    await _playerServicee.playSong(index);
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    await _playerServicee.togglePlayPause();
    notifyListeners();
  }

  Future<void> playNext() async {
    final queue = getCurrentQueue();
    await _playerServicee.next(queue: queue);
    notifyListeners();
  }

  Future<void> playPrevious() async {
    final queue = getCurrentQueue();
    await _playerServicee.previous(queue: queue);
    notifyListeners();
  }

  Future<void> stopPlayer() async {
    await _playerServicee.audioPlayer.stop();
    notifyListeners();
  }

  Future<void> setMiniPlayerVisibility(bool value) async {
    _showMiniPlayer = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showMiniPlayer', value);
  }

  Future<void> _loadMiniPlayerFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _showMiniPlayer = prefs.getBool('showMiniPlayer') ?? true;
    notifyListeners();
  }


  Future<void> setUserPlaylist(
      List<Song> songs, { // Assuming UserSong.toSong() returns a Song model
        int startIndex = 0,
      }) async {
    if (songs.isEmpty) return;

    _userPlaylistSongs =
        songs.map((s) => NowPlayingSong.fromAny(s)).toList(); // Using a versatile constructor
    _currentSource = PlaylistSource.userPlaylist;
    await _playerServicee.setPlaylist(
      _userPlaylistSongs,
      startIndex: startIndex,
    );
    await _playerServicee.resume(); // Auto-play
    notifyListeners();
  }
}
