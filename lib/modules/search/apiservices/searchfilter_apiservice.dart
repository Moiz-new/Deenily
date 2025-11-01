// searchfilter_apiservice.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../Core/Constant/api_constant.dart';
import '../../../models/SearchResultResponse.dart'; // Change this import

class SearchfilterApiservice {
  Future<List<SearchSong>> fetchSongs({String? searchQuery}) async { // Change return type
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found");
    }

    // Build URL with query parameter if search query is provided
    final uri = Uri.parse('${ApiConstant.baseUrl}${ApiConstant.searchsongs}')
        .replace(queryParameters: searchQuery != null && searchQuery.isNotEmpty
        ? {'search': searchQuery}
        : null);

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> songsData = data['songs'] ?? [];
      return songsData.map((e) => SearchSong.fromJson(e)).toList(); // Change this line
    } else if (response.statusCode == 401) {
      throw Exception("Unauthorized: Invalid or expired token");
    } else {
      throw Exception("Failed to fetch songs: ${response.statusCode}");
    }
  }
}