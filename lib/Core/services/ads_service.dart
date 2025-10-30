import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:deenily/Core/Constant/api_constant.dart';
import '../../models/ads_model.dart';
import '../utils/logger_utils.dart';

class AdService {

  Future<AdModel?> getUserAd({required String token}) async {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.adsEndpoint);
    LoggerUtil.info('GET $url', tag: 'AdService');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      LoggerUtil.info('Response Code: ${response.statusCode}', tag: 'AdService');
      LoggerUtil.info('Response Body: ${response.body}', tag: 'AdService');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['ad'] != null) {
          return AdModel.fromJson(data);
        } else {
          LoggerUtil.info('No ad found in response', tag: 'AdService');
        }
      } else {
        LoggerUtil.info('Failed to fetch ad: ${response.statusCode}', tag: 'AdService');
      }
    } catch (e) {
      LoggerUtil.info('Error fetching ad: $e', tag: 'AdService');
    }
    return null;
  }
}
