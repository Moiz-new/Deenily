import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/app_state_provider.daet.dart';
import 'package:flutter/foundation.dart';
import '../models/artist_model.dart';
import '../modules/search/apiservices/artist_apiservice.dart';

class ArtistsProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  ArtistsResponse? _artistsResponse;

  Artist? _selectedArtist; // selected artist
  List<Song> get artistSongs => _selectedArtist?.songs ?? [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ArtistsResponse? get artistsResponse => _artistsResponse;
  Artist? get selectedArtist => _selectedArtist;

  /// Fetch all artists
  Future<void> fetchArtists(AuthStateProvider appState) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await ArtistService.fetchArtists();
      if (result != null && result.success) {
        final currentUserId = appState.userid; // AppStateProvider se userid

        // Set isFollowed based on current user
        for (var artist in result.artists) {
          artist.isFollowed = artist.followers.any((f) => f.id == currentUserId);
        }

        _artistsResponse = result;
      } else {
        _errorMessage = 'Failed to load artists';
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  /// Set selected artist
  void setSelectedArtist(Artist artist) {
    _selectedArtist = artist;
    notifyListeners();
  }

  /// Clear selected artist
  void clearSelection() {
    _selectedArtist = null;
    notifyListeners();
  }

  /// Toggle follow/unfollow for an artist
  Future<void> toggleFollowArtist(String artistId, AuthStateProvider appState) async {
    if (appState.jwtToken.isEmpty){
      await appState.loadTokenFromPrefs();
    }
    try {

      ///Find the artist in current list
      final artist = getArtistById(artistId);
      if (artist ==null)return;

      bool newFollowState =false;
      if(artist.isFollowed){
        //already followed -> Unfollow

        final success =await ArtistService.unfollowArtist(artistId: artistId,
        );
        if(success) newFollowState =false;
      }
      else{
        //not followed ->Follow
        final success = await ArtistService.followArtist(artistId: artistId,
        );
        if(success) newFollowState =true;
      }

      // Update in artists list
      if (_artistsResponse != null) {
        final index = _artistsResponse!.artists.indexWhere((a) => a.id == artistId);
        if (index != -1) {
          _artistsResponse!.artists[index].isFollowed = newFollowState;
        }
      }

      // Update selected artist if it matches
      if (_selectedArtist != null && _selectedArtist!.id == artistId) {
        _selectedArtist!.isFollowed = newFollowState;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error following/unfollowing artist: $e');
    }
  }

  /// Follow an artist
  // Future<void> followArtist(String artistId, AppStateProvider appState) async {
  //   if (appState.jwtToken.isEmpty) {
  //     await appState.loadTokenFromPrefs();
  //   }
  //
  //   try {
  //     final success = await ArtistService.followArtist(
  //       artistId: artistId,
  //       token: appState.jwtToken,
  //     );
  //
  //     if (success) {
  //       // Update in artists list
  //       if (_artistsResponse != null) {
  //         final index = _artistsResponse!.artists.indexWhere((a) => a.id == artistId);
  //         if (index != -1) {
  //           _artistsResponse!.artists[index].isFollowed = true;
  //         }
  //       }
  //
  //       // Update selected artist if it matches
  //       if (_selectedArtist != null && _selectedArtist!.id == artistId) {
  //         _selectedArtist!.isFollowed = true;
  //       }
  //
  //       notifyListeners();
  //     }
  //   } catch (e) {
  //     debugPrint("Error following artist: $e");
  //   }
  // }



  /// Helper method: Get artist by ID
  /// ---------------------------
  Artist? getArtistById(String artistId) {
    if (_artistsResponse == null) return null;
    try {
      return _artistsResponse!.artists.firstWhere((a) => a.id == artistId);
    } catch (e) {
      return null; // Not found
    }
  }








}
