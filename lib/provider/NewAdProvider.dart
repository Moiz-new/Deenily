import 'package:flutter/material.dart';
import '../Core/services/NewAdService.dart';
import '../models/NewAdModel.dart';


class AdProvider extends ChangeNotifier {
  final AdService _adService = AdService();

  AdModel? _currentAd;
  bool _isLoading = false;
  String? _error;
  int _skipCount = 0;
  static const int _skipThreshold = 3;
  int _completePlayCount = 0; // NEW: Track complete plays

  int get skipCount => _skipCount;
  int get completePlayCount => _completePlayCount; // NEW

  AdModel? get currentAd => _currentAd;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get shouldShowAd => _skipCount >= _skipThreshold && _currentAd != null;


  void incrementSkipCount() {
    _skipCount++;
    notifyListeners();
  }

  void resetSkipCount() {
    _skipCount = 0;
    notifyListeners();
  }

  // NEW: Methods for complete play tracking
  void incrementCompletePlayCount() {
    _completePlayCount++;
    notifyListeners();
  }

  void resetCompletePlayCount() {
    _completePlayCount = 0;
    notifyListeners();
  }



  // Fetch ad from API
  Future<bool> fetchAd(String jwtToken) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final ad = await _adService.fetchAd(jwtToken);
      if (ad != null) {
        _currentAd = ad;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'No ad available';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearAd() {
    _currentAd = null;
    notifyListeners();
  }


  // Track previous clicks
  int _previousCount = 0;
  int get previousCount => _previousCount;

  void incrementPreviousCount() {
    _previousCount++;
    notifyListeners();
  }

  void resetPreviousCount() {
    _previousCount = 0;
    notifyListeners();
  }

}