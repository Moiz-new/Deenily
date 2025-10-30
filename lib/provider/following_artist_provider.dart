import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/foundation.dart';
import '../models/user_following_artists_model.dart';
import '../modules/search/apiservices/artist_apiservice.dart';

class FollowingArtistProvider extends ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  List<FollowingArtist> _followingArtists = [];
  List<FollowingArtist> get followingArtists => _followingArtists;

  int _totalFollowing = 0;
  int get totalFollowing => _totalFollowing;

  FollowingArtist? _selectedArtist;
  FollowingArtist? get selectedArtist => _selectedArtist;

  bool _loadingArtistDetails = false;
  bool get loadingArtistDetails => _loadingArtistDetails;

  /// Fetch Following Artists
  Future<void> fetchFollowingArtists(AuthStateProvider appState) async {
    if (appState.jwtToken.isEmpty) {
      await appState.loadTokenFromPrefs();
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final response =
      await ArtistService.getUserFollowing(token: appState.jwtToken);

      if (response != null && response['success'] == true) {
        _totalFollowing = response['totalFollowing'] ?? 0;

        final followingList = response['following'] as List<dynamic>?;
        if (followingList != null) {
          _followingArtists = followingList
              .map((json) => FollowingArtist.fromJson(json))
              .toList();
        } else {
          _followingArtists = [];
        }
      } else {
        _error = response?['message'] ?? "Something went wrong";
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) {
        print('Error fetching following artists: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Fetch Artist Details with Songs
  Future<void> fetchArtistDetails(String artistId, AuthStateProvider appState) async {
    if (appState.jwtToken.isEmpty) {
      await appState.loadTokenFromPrefs();
    }

    _loadingArtistDetails = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ArtistService.getArtistDetails(
        artistId: artistId,
        token: appState.jwtToken,
      );

      if (response != null && response['success'] == true) {
        final artistData = response['artist'];
        if (artistData != null) {
          _selectedArtist = FollowingArtist.fromJson(artistData);
        } else {
          _error = "Artist data not found";
        }
      } else {
        _error = response?['message'] ?? "Failed to fetch artist details";
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) {
        print('Error fetching artist details: $e');
      }
    } finally {
      _loadingArtistDetails = false;
      notifyListeners();
    }
  }

  /// Set the selected artist
  void setSelectedArtist(FollowingArtist artist) {
    _selectedArtist = artist;
    notifyListeners();
  }

  /// Clear selected artist
  void clearSelectedArtist() {
    _selectedArtist = null;
    notifyListeners();
  }

  /// Unfollow artist
  Future<void> unfollowArtist(String artistId, AuthStateProvider appState) async {
    if (appState.jwtToken.isEmpty) {
      await appState.loadTokenFromPrefs();
    }

    _loading = true;
    notifyListeners();

    try {
      bool success = await ArtistService.unfollowArtist(artistId: artistId);

      if (success) {
        _followingArtists.removeWhere((artist) => artist.id == artistId);
        _totalFollowing = _followingArtists.length;

        // Clear selected artist if it was unfollowed
        if (_selectedArtist?.id == artistId) {
          _selectedArtist = null;
        }
      } else {
        if (kDebugMode) {
          print('Failed to unfollow artist');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error unfollowing artist: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}