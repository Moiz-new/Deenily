import 'package:deenily/provider/SongsStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'albums_provider.dart';
import 'app_state_provider.daet.dart';
import 'mixedsong_provider.dart';
import 'tagsongs_provider.dart';
import 'trandingsongs_provider.dart';

class HomeContentProvider extends ChangeNotifier {
  bool isLoading = true;

  Future<void> loadAllData(BuildContext context) async {
    try {
      final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
      final trendingProvider = Provider.of<TrendingProvider>(context, listen: false);
      final mixedSongProvider = Provider.of<MixedSongProvider>(context, listen: false);
      final albumsProvider = Provider.of<AlbumsProvider>(context, listen: false);
      final appState = Provider.of<SongsStateProvider>(context, listen: false);

      // Parallel fetching
      await Future.wait([
        dashboardProvider.fetchDashboardTags(),
        trendingProvider.fetchTrendingSongs(),
        mixedSongProvider.fetchMixedSongs(),
        albumsProvider.fetchAlbums(),
        appState.fetchAllSongs(),
      ]);
    } catch (e) {
      debugPrint("Error loading home data: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
