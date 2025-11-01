import 'dart:async';
import 'package:flutter/material.dart';
import '../models/SearchResultResponse.dart'; // Change this import
import '../modules/search/apiservices/searchfilter_apiservice.dart';

class Searchprovider extends ChangeNotifier {
  final SearchfilterApiservice _service = SearchfilterApiservice();
  List<SearchSong> _songs = []; // Change type here
  bool _isLoading = false;
  String _currentQuery = '';
  Timer? _debounceTimer;

  List<SearchSong> get songs => _songs; // Change type here
  bool get isLoading => _isLoading;

  // Initial fetch - loads all songs without search query
  Future<void> fetchSongs() async {
    _isLoading = true;
    notifyListeners();

    try {
      final fetchedSongs = await _service.fetchSongs();
      _songs = fetchedSongs;
    } catch (e) {
      debugPrint("Error fetching songs: $e");
      _songs = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search with API call - triggers after 3 characters with debounce
  void searchAllFields(String query) {
    query = query.trim();
    _currentQuery = query;

    // Cancel previous timer if exists
    _debounceTimer?.cancel();

    // If less than 3 characters, fetch all songs
    if (query.length < 3) {
      _debounceTimer = Timer(const Duration(milliseconds: 300), () {
        fetchSongs();
      });
      return;
    }

    // Debounce: Wait 500ms after user stops typing
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchFromApi(query);
    });
  }

  // Private method to call API with search query
  Future<void> _searchFromApi(String query) async {
    if (query.length < 3) return;

    _isLoading = true;
    notifyListeners();

    try {
      final fetchedSongs = await _service.fetchSongs(searchQuery: query);
      // Only update if query hasn't changed during API call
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