import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:deenily/Core/utils/logger_utils.dart';
import 'package:deenily/Core/Constant/api_constant.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/dashboard_tagmodel.dart';

class DashboardService {
  Future<DashboardTagsModel?> getDashboardTags() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.tagsongs);
    LoggerUtil.info('GET $url', tag: 'DashboardService');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      LoggerUtil.info(
        'Response: ${response.statusCode}',
        tag: 'DashboardService',
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        // Log the actual response structure to help debug
        LoggerUtil.info(
          'Response body structure: success=${jsonData['success']}, tags count=${(jsonData['tags'] as List?)?.length ?? 0}',
          tag: 'DashboardService',
        );

        // Additional validation
        if (jsonData['tags'] != null && jsonData['tags'] is List) {
          LoggerUtil.info(
            'First tag example: ${jsonData['tags'].isNotEmpty ? jsonData['tags'][0] : "empty"}',
            tag: 'DashboardService',
          );
        }

        return DashboardTagsModel.fromJson(jsonData);
      } else {
        LoggerUtil.error(
          'Failed to load dashboard tags: ${response.statusCode} - ${response.body}',
          tag: 'DashboardService',
        );
        return null;
      }
    } catch (e, stack) {
      LoggerUtil.error('Exception: $e', tag: 'DashboardService');
      LoggerUtil.error('Stack: $stack', tag: 'DashboardService');
      return null;
    }
  }
}