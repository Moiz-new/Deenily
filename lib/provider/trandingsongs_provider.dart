import 'package:flutter/material.dart';
import '../../Core/utils/logger_utils.dart';
import '../models/tranding_songs_model.dart';
import '../services/api_services/trandingsongs_apiservice.dart';

class TrendingProvider extends ChangeNotifier {
  TrandingSongsModel? _trendingData;
  TrandingSongsModel? get trendingData => _trendingData;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  /// Fetch trending songs
  Future<void> fetchTrendingSongs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();


    try {
      final data = await TrendingApiService.fetchTrendingSongs();
      if (data != null) {
        _trendingData = data;
        LoggerUtil.info('Trending songs fetched successfully', tag: 'TrendingProvider');
      } else {
        _error = 'Failed to fetch trending songs';
        LoggerUtil.error(_error!, tag: 'TrendingProvider');
      }
    } catch (e, st) {
      _error = 'Error: $e';
    }

    _isLoading = false;
    notifyListeners();
  }
}
