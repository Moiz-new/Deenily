import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

class FavoritesStateProvider extends ChangeNotifier {
  final Set<String> _favoriteSongIds = {};
  final Set<String> _favoriteLoadingIds = {};
  List<Song> _favoriteSongs = [];
  bool _favoritesLoading = false;
  String _jwtToken = '';

  List<Song> get favoriteSongs => _favoriteSongs;

  bool get favoritesLoading => _favoritesLoading;

  int get favoriteSongsCount => _favoriteSongs.length;

  Set<String> get favoriteSongIds => _favoriteSongIds;

  bool isFavorite(String songId) => _favoriteSongIds.contains(songId);

  bool isFavoriteLoading(String songId) => _favoriteLoadingIds.contains(songId);

  void setJwtToken(String token) {
    _jwtToken = token;
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favoriteSongs') ?? [];
    _favoriteSongIds.clear();
    _favoriteSongIds.addAll(favList);
    notifyListeners();
  }

  Future<void> fetchFavoriteSongs() async {
    final prefs = await SharedPreferences.getInstance();
    _jwtToken = prefs.getString('jwtToken') ?? '';
    if (_jwtToken.isEmpty) return;

    _favoritesLoading = true;
    notifyListeners();

    try {
      print("Fetching all favorites...");
      final songs = await FavoriteSongsService.fetchAllFavorites(_jwtToken);

      _favoriteSongs = songs;
      _favoriteSongIds
        ..clear()
        ..addAll(songs.map((s) => s.id)); // ✅ sync IDs

      notifyListeners(); // ✅ Important: trigger rebuild immediately
    } catch (e) {
      _favoriteSongs = [];
      debugPrint('Error fetching favorites: $e');
    } finally {
      _favoritesLoading = false;
      notifyListeners(); // ✅ keep this too (for loading state)
    }
  }


  Future<void> toggleFavoriteSong(String songId) async {
    if (_jwtToken.isEmpty) throw Exception('User must be logged in');
    if (_favoriteLoadingIds.contains(songId)) return;

    _favoriteLoadingIds.add(songId);
    notifyListeners();

    try {
      // Send string ID directly
      final ids = await FavoriteSongService.toggleFavoriteSong(songId);

      _favoriteSongIds
        ..clear()
        ..addAll(ids);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favoriteSongs', _favoriteSongIds.toList());
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
    } finally {
      _favoriteLoadingIds.remove(songId);
      notifyListeners();
    }
  }

  Future<void> removeFavoriteSong(String songId) async {
    if (_jwtToken.isEmpty) return;
    if (_favoriteLoadingIds.contains(songId)) return;

    // Safely parse the String ID to an int.
    final int? songIdInt = int.tryParse(songId);

    if (songIdInt == null || songIdInt <= 0) {
      debugPrint('Error: Cannot parse songId "$songId" to a valid integer for removal.');
      return;
    }

    _favoriteLoadingIds.add(songId);
    notifyListeners();

    try {
      // ✅ FIXED LINE: Passing the correctly parsed integer.
      final ids = await FavoriteSongService.removeFavoriteSong(songId);
      _favoriteSongIds.clear();
      _favoriteSongIds.addAll(ids);

      _favoriteSongs.removeWhere((song) => song.id == songId);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favoriteSongs', _favoriteSongIds.toList());
    } catch (e) {
      debugPrint('Error removing favorite song: $e');
    } finally {
      _favoriteLoadingIds.remove(songId);
      notifyListeners();
    }
  }

  Future<void> removeFfavoriteSong(String songId) async {
    if (_jwtToken.isEmpty) return;
    if (_favoriteLoadingIds.contains(songId)) return;

    _favoriteLoadingIds.add(songId);
    notifyListeners();

    try {
      final ids = await FavoriteSongService.removeFavoriteSong(songId);
      _favoriteSongIds.clear();
      _favoriteSongIds.addAll(ids);

      _favoriteSongs.removeWhere((song) => song.id == songId);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favoriteSongs', _favoriteSongIds.toList());
    } catch (e) {
      debugPrint('Error removing favorite song: $e');
    } finally {
      _favoriteLoadingIds.remove(songId);
      notifyListeners();
    }
  }

  Future<void> removeFavoriteAndRefresh(String songId) async {
    try {
      await removeFavoriteSong(songId);
      await fetchFavoriteSongs();
    } catch (e) {
      debugPrint('Error removing favorite: $e');
    }
  }
}
