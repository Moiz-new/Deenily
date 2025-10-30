import 'package:flutter/material.dart';

import '../modules/search/apiservices/artist_apiservice.dart';

class ArtistStateProvider extends ChangeNotifier {
  final Map<String, bool> _artistFollowState = {};
  String _jwtToken = '';
  String _userid = '';

  bool isArtistFollowed(String artistId) => _artistFollowState[artistId] ?? false;

  void setJwtToken(String token) {
    _jwtToken = token;
  }

  void setUserId(String id) {
    _userid = id;
  }

  Future<void> toggleFollowArtist(String artistId) async {
    if (_jwtToken.isEmpty) return;

    final currentlyFollowed = _artistFollowState[artistId] ?? false;

    // Optimistic update
    _artistFollowState[artistId] = !currentlyFollowed;
    notifyListeners();

    try {
      bool success = false;

      if (!currentlyFollowed) {
        success = await ArtistService.followArtist(
          artistId: artistId,
        );
      } else {
        success = await ArtistService.unfollowArtist(
          artistId: artistId,
        );
      }

      if (!success) {
        _artistFollowState[artistId] = currentlyFollowed;
      }
    } catch (e) {
      _artistFollowState[artistId] = currentlyFollowed;
      debugPrint('Error toggling follow state: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> toggleUnfollowArtist(String artistId, {required String jwtToken}) async {
    final currentlyFollowed = _artistFollowState[artistId] ?? false;
    _artistFollowState[artistId] = false;
    notifyListeners();

    try {
      final success = await ArtistService.unfollowArtist(
        artistId: artistId,
      );

      if (!success) {
        _artistFollowState[artistId] = currentlyFollowed;
      }
    } catch (e) {
      _artistFollowState[artistId] = currentlyFollowed;
      debugPrint('Error unfollowing artist: $e');
    } finally {
      notifyListeners();
    }
  }
}