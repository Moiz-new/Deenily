import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../Core/services/ads_service.dart';
import '../Core/utils/logger_utils.dart';
import '../models/ads_model.dart';
import 'app_state_provider.daet.dart';

class AdProvider extends ChangeNotifier {
  AdModel? _currentAd;
  bool _isLoading = false;

  AdModel? get currentAd => _currentAd;
  bool get isLoading => _isLoading;

  /// Fetches a random ad from API (video/audio/image)
  Future<void> fetchUserAd(context) async {
    try {
      _isLoading = true;
      notifyListeners();

      //Get token
      final token = Provider.of<AuthStateProvider>(context, listen: false).jwtToken;
      final adService = AdService();

      LoggerUtil.info('Fetching user ad...', tag: 'AdProvider');
      final ad = await adService.getUserAd(token: token);

      if (ad != null) {
        _currentAd = ad;
        LoggerUtil.info('Fetched Ad: ${ad.title} (${ad.type})', tag: 'AdProvider');
      } else {
        LoggerUtil.info('No ad received from API', tag: 'AdProvider');
      }
    } catch (e) {
      LoggerUtil.info('Error fetching ad: $e', tag: 'AdProvider');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clears the current ad (optional)
  void clearAd() {
    _currentAd = null;
    notifyListeners();
  }
}
