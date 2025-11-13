import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../Core/Constant/api_constant.dart';
import '../../../Core/utils/logger_utils.dart';
import '../../../models/faqmodel.dart';

class SettingApiService {
  /// Delete user account
  static Future<bool> deleteAccount(String token) async {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.deleteAccount);
    LoggerUtil.info('DELETE $url', tag: 'Delete Account');
    print('🟡 [DeleteAccount] API URL: $url');

    try {
      print('🟡 [DeleteAccount] Sending DELETE request...');
      print(
        '🟡 [DeleteAccount] Headers: ${{'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}}',
      );

      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('🟢 [DeleteAccount] Response received');
      print('🟢 [DeleteAccount] Status Code: ${response.statusCode}');
      print('🟢 [DeleteAccount] Response Body: ${response.body}');

      LoggerUtil.info(
        'Response: ${response.statusCode} ${response.body}',
        tag: 'Delete Account',
      );

      if (response.statusCode == 200) {
        print('🟢 [DeleteAccount] 200 OK — parsing JSON');
        final data = jsonDecode(response.body);
        print('🟢 [DeleteAccount] Parsed data: $data');

        final isSuccess =
            data['success'] == true ||
            (data['message']?.toString().toLowerCase().contains(
                  'account deleted',
                ) ??
                false);

        print('🟢 [DeleteAccount] Success flag: $isSuccess');

        if (isSuccess) {
          print('✅ [DeleteAccount] Account deleted successfully');
          LoggerUtil.info(
            '✅ Account deleted successfully',
            tag: 'Delete Account',
          );
          return true;
        } else {
          print(
            '❌ [DeleteAccount] Deletion failed: ${data['message'] ?? response.body}',
          );
          LoggerUtil.error(
            '❌ Failed to delete account: ${data['message'] ?? response.body}',
            tag: 'Delete Account',
          );
          return false;
        }
      } else {
        print('❌ [DeleteAccount] Non-200 status: ${response.statusCode}');
        LoggerUtil.error(
          '❌ Delete account failed with status code: ${response.statusCode}',
          tag: 'Delete Account',
        );
        return false;
      }
    } catch (e, stackTrace) {
      print('🚨 [DeleteAccount] Exception: $e');
      print('🚨 [DeleteAccount] Stack trace: $stackTrace');
      LoggerUtil.error(
        '🚨 Exception while deleting account: $e\n$stackTrace',
        tag: 'Delete Account',
      );
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchTermsCondition() async {
    try {
      final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.termandcondtion);
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );
      LoggerUtil.info('GET $url', tag: 'TermsConditionService');
      LoggerUtil.info(
        'Response Code: ${response.statusCode}',
        tag: 'TermsConditionService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        LoggerUtil.info('Response Body: $data', tag: 'TermsConditionService');

        // Expected format: { "success": true, "data": { "title": "...", "sections": [...] } }
        if (data['success'] == true && data['data'] != null) {
          return data['data']; // Return the structured Map
        } else {
          LoggerUtil.error(
            'Invalid response structure',
            tag: 'TermsConditionService',
          );
          return null;
        }
      } else {
        LoggerUtil.error(
          'Failed to fetch terms. Status: ${response.statusCode}',
          tag: 'TermsConditionService',
        );
        return null;
      }
    } catch (e) {
      LoggerUtil.error(
        'Error fetching terms: $e',
        tag: 'TermsConditionService',
      );
      return null;
    }
  }

  /// Fetch FAQs
  Future<FaqModel?> fetchFaqs() async {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.faqs);
    // e.g. ApiConstant.faqEndpoint = "/api/auth/faqs" or "/api/auth/fandq"
    LoggerUtil.info('GET $url', tag: 'SettingApiService – FAQs');

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      LoggerUtil.info(
        'Response Status: ${response.statusCode}',
        tag: 'SettingApiService – FAQs',
      );
      LoggerUtil.info(
        'Response Body: ${response.body}',
        tag: 'SettingApiService – FAQs',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['faqs'] != null) {
          return FaqModel.fromJson(data);
        } else {
          LoggerUtil.error(
            'Invalid FAQs response structure',
            tag: 'SettingApiService – FAQs',
          );
          return null;
        }
      } else {
        LoggerUtil.error(
          'Failed to fetch FAQs, status code: ${response.statusCode}',
          tag: 'SettingApiService – FAQs',
        );
        return null;
      }
    } catch (e, st) {
      LoggerUtil.error(
        'Exception fetching FAQs: $e\n$st',
        tag: 'SettingApiService – FAQs',
      );
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchPrivacyPolicy() async {
    try {
      final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.privacyPolicy);
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );
      LoggerUtil.info('GET $url', tag: 'PrivacyPolicyService');
      LoggerUtil.info(
        'Response Code: ${response.statusCode}',
        tag: 'PrivacyPolicyService',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint("---------Privacy$data");

        if (data['success'] == true && data['data'] != null) {
          return data['data'];
        } else {
          LoggerUtil.error(
            'Invalid response structure',
            tag: 'PrivacyPolicyService',
          );
          return null;
        }
      } else {
        LoggerUtil.error(
          'Failed to fetch policy. Status: ${response.statusCode}',
          tag: 'PrivacyPolicyService',
        );
        return null;
      }
    } catch (e) {
      LoggerUtil.error(
        'Error fetching policy: $e',
        tag: 'PrivacyPolicyService',
      );
      return null;
    }
  }
}
