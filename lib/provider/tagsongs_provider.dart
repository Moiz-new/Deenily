import 'dart:convert';

import 'package:deenily/Core/Constant/api_constant.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:deenily/Core/utils/logger_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dashboard_tagmodel.dart';
import '../services/api_services/song_bytags_apiservice.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  List<SongData> _tags = [];
  List<SongData> get tags => _tags;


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
        print(";;;;;;;;;;;;;;;${response.tags?.length.toString()}");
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


  Future<void> fetchTags() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');
      final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.tagsongs);

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint("Tags fetched successfully: ${data['tags']}");

        final tagsList = (data['tags'] as List)
            .map((tagJson) => DashboardTagsModel.fromJson(tagJson))
            .toList();
        debugPrint("Tags fetched successfully: ${tagsList.first.toJson()}");

        // _tags = tagsList;
      } else {
        debugPrint("Failed to fetch tags: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching tags: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
