import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../Core/Constant/api_constant.dart';
import '../../models/songs_model.dart';




/// Get all songs

Future<List<Song>> fetchSongs() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('jwtToken');

  if (token == null) {
    throw Exception('No token found');
  }

  final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.allsongs);

  final response = await http.get(
    url,
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
  );

  print("AlllllllSongssssssss${response.body}");
  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body)['songs'];
    return data.map((json) => Song.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load songs');
  }
}
