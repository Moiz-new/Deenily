import 'package:flutter/material.dart';

import 'ArtistStateProvider.dart';
import 'AuthStateProvider.dart';
import 'FavoritesStateProvider.dart';
import 'PlayerStateProvider.dart';
import 'SongsStateProvider.dart';

class AppStateProvider extends ChangeNotifier {
  final AuthStateProvider authState;
  final PlayerStateProvider playerState;
  final SongsStateProvider songsState;
  final FavoritesStateProvider favoritesState;
  final ArtistStateProvider artistState;

  AppStateProvider({
    required this.authState,
    required this.playerState,
    required this.songsState,
    required this.favoritesState,
    required this.artistState,
  }) {
    // Listen to all sub-providers
    authState.addListener(_onSubProviderChanged);
    playerState.addListener(_onSubProviderChanged);
    songsState.addListener(_onSubProviderChanged);
    favoritesState.addListener(_onSubProviderChanged);
    artistState.addListener(_onSubProviderChanged);
  }

  void _onSubProviderChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    authState.removeListener(_onSubProviderChanged);
    playerState.removeListener(_onSubProviderChanged);
    songsState.removeListener(_onSubProviderChanged);
    favoritesState.removeListener(_onSubProviderChanged);
    artistState.removeListener(_onSubProviderChanged);
    super.dispose();
  }
}
