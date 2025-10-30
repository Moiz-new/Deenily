import 'package:flutter/material.dart';

import 'package:deenily/Core/utils/logger_utils.dart';

import '../models/dashboard_tagmodel.dart';
import '../services/api_services/song_bytags_apiservice.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  DashboardTagsModel? _dashboardData;
  DashboardTagsModel? get dashboardData => _dashboardData;

  // For selected tag and its songs
  TagData? _selectedTag;
  TagData? get selectedTag => _selectedTag;

  // Fetch dashboard tags
  Future<void> fetchDashboardTags() async {
    _isLoading = true;
    notifyListeners();

    LoggerUtil.info('Fetching dashboard tags...', tag: 'DashboardProvider');

    try {
      final response = await _dashboardService.getDashboardTags();

      if (response != null && response.success == true) {
        _dashboardData = response;
        LoggerUtil.info('Dashboard tags fetched successfully', tag: 'DashboardProvider');
      } else {
        LoggerUtil.error('Failed to fetch dashboard tags', tag: 'DashboardProvider');
      }
    } catch (e, stack) {
      LoggerUtil.error('Error in fetchDashboardTags: $e', tag: 'DashboardProvider');
      LoggerUtil.error('Stack: $stack', tag: 'DashboardProvider');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Select tag and load its songs
  void selectTag(TagData tag) {
    _selectedTag = tag;
    LoggerUtil.info('Selected tag: ${tag.tag}', tag: 'DashboardProvider');
    notifyListeners();
  }

  // Clear selection
  void clearSelectedTag() {
    _selectedTag = null;
    LoggerUtil.info('Cleared selected tag', tag: 'DashboardProvider');
    notifyListeners();
  }
}
