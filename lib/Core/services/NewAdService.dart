import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/NewAdModel.dart';

class AdService {
  static const String _baseUrl = 'https://api.deenily.com/api/ad/getuserads';

  Future<AdModel?> fetchAd(String jwtToken) async {
    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwtToken',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['ad'] != null) {
          return AdModel.fromJson(data['ad']);
        }
      }
      return null;
    } catch (e) {
      print('Error fetching ad: $e');
      return null;
    }
  }
}
