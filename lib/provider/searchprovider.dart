import 'dart:async';
import 'package:flutter/material.dart';
import '../models/SearchResultResponse.dart';
import '../modules/search/apiservices/searchfilter_apiservice.dart';

class SearchProvider extends ChangeNotifier {
  final SearchFilterApiService _service = SearchFilterApiService();

  List<SearchSong> _songs = [];
  bool _isLoading = false;
  String _currentQuery = '';
  Timer? _debounceTimer;

  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  List<SearchSong> get songs => _songs;
  bool get isLoading => _isLoading;

  // Initial fetch - loads all pages of songs
  Future<void> fetchSongs() async {
    _isLoading = true;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();

    try {
      List<SearchSong> allSongs = [];

      while (_hasMore) {
        final fetchedSongs = await _service.fetchSongs(
          page: _currentPage,
          limit: 20, // adjust if your API supports a different limit
        );

        if (fetchedSongs.isEmpty) {
          _hasMore = false;
        } else {
          allSongs.addAll(fetchedSongs);
          _currentPage++;
        }

        // Safety stop: prevent infinite loop
        if (fetchedSongs.length < 20) {
          _hasMore = false;
        }
      }

      _songs = allSongs;
    } catch (e) {
      debugPrint("Error fetching songs: $e");
      _songs = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Optional: "Load More" for pagination (useful for scroll)
  Future<void> loadMoreSongs() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final fetchedSongs = await _service.fetchSongs(
        page: _currentPage,
        limit: 20,
      );

      if (fetchedSongs.isEmpty) {
        _hasMore = false;
      } else {
        _songs.addAll(fetchedSongs);
        _currentPage++;
      }
    } catch (e) {
      debugPrint("Error loading more songs: $e");
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Debounced search
  void searchAllFields(String query) {
    query = query.trim();
    _currentQuery = query;
    _debounceTimer?.cancel();

    if (query.length < 3) {
      _debounceTimer = Timer(const Duration(milliseconds: 300), () {
        fetchSongs();
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchFromApi(query);
    });
  }

  Future<void> _searchFromApi(String query) async {
    if (query.length < 3) return;

    _isLoading = true;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();

    try {
      final fetchedSongs = await _service.fetchSongs(searchQuery: query);
      if (_currentQuery == query) {
        _songs = fetchedSongs;
      }
    } catch (e) {
      debugPrint("Error searching songs: $e");
      if (_currentQuery == query) {
        _songs = [];
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _currentQuery = '';
    _debounceTimer?.cancel();
    fetchSongs();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
