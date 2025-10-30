// lib/providers/albums_provider.dart
import 'package:flutter/foundation.dart';
import '../models/albums_model.dart';
import '../services/api_services/ablums_apiservice.dart';

class AlbumsProvider extends ChangeNotifier {
  final ApiClient _apiClient;

  AlbumsProvider(this._apiClient);

  /// Albums list
  List<Album> _albums = [];
  List<Album> get albums => _albums;

  /// Loading state
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Error message
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Fetch albums from API and update state
  Future<void> fetchAlbums() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.getAlbums();
      _albums = response?.albums ?? [];
      if (_albums.isEmpty) {
        _errorMessage = 'No albums found';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear all albums and errors
  void clear() {
    _albums = [];
    _errorMessage = null;
    notifyListeners();
  }

  /// Selected album
  Album? _selectedAlbum;
  Album? get selectedAlbum => _selectedAlbum;

  /// Songs of selected album
  List<Song> get albumSongs => _selectedAlbum?.songs ?? [];

  /// Set selected album
  void setSelectedAlbum(Album album) {
    _selectedAlbum = album;
    notifyListeners();
  }

  /// Clear selected album
  void clearSelection() {
    _selectedAlbum = null;
    notifyListeners();
  }
}
