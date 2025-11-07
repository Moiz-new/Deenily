import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:deenily/Core/Constant/api_constant.dart';
import '../../models/ads_model.dart';
import '../utils/logger_utils.dart';

class AdService {

  Future<AdModel?> getUserAd({required String token}) async {
    print("📡 Fetching ad...");
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.adsEndpoint);
    print("🌐 URL: $url");
    print("🔑 Token: $token");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("📥 Response received!");
      print("📊 Status Code: ${response.statusCode}");
      print("🧾 Body: ${response.body}");

      if (response.statusCode == 200) {
        print("✅ Status 200 — parsing response...");
        final data = json.decode(response.body);
        print("🧠 Parsed JSON: $data");

        if (data['success'] == true && data['ad'] != null) {
          print("🎯 Ad found! Creating AdModel...");
          return AdModel.fromJson(data);
        } else {
          print("⚠️ No ad found or success=false");
        }
      } else {
        print("❌ Failed to fetch ad. Status: ${response.statusCode}");
        print("🚨 Response Body: ${response.body}");
      }
    } catch (e) {
      print("💥 Exception occurred: $e");
    }

    print("🔚 Returning null (no ad)");
    return null;
  }
}
