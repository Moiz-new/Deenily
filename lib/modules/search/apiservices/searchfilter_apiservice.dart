import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Core/Constant/api_constant.dart';
import '../../../models/SearchResultResponse.dart';

class SearchFilterApiService {
  Future<List<SearchSong>> fetchSongs({
    String? searchQuery,
    int page = 1,
    int limit = 20,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    print('🔑 Token: $token');

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found");
    }

    // Build query params
    final Map<String, String> params = {
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (searchQuery != null && searchQuery.isNotEmpty) {
      params['search'] = searchQuery;
    }

    final uri = Uri.parse('${ApiConstant.baseUrl}${ApiConstant.searchsongs}')
        .replace(queryParameters: params);

    print('📡 Fetching songs from: $uri');

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('📩 Response code: ${response.statusCode}');
    print('📩 Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> songsData = data['songs'] ?? [];

      return songsData.map((e) => SearchSong.fromJson(e)).toList();
    } else if (response.statusCode == 401) {
      throw Exception("Unauthorized: Invalid or expired token");
    } else {
      throw Exception("Failed to fetch songs: ${response.statusCode}");
    }
  }
}
