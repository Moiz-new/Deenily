import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../../Core/Constant/api_constant.dart';
import '../../../Core/utils/logger_utils.dart';

class NumberAuth {

 // Register Number
  Future<Map<String, dynamic>> sendOtp(String mobile) async {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.sendOtp);
    LoggerUtil.info('POST $url', tag: 'AuthService');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': mobile}),
      );
      print(mobile);

      LoggerUtil.info('Response: ${response.statusCode} ${response.body}',
        tag: 'AuthService',
      );

      //  Handle status codes properly
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Success response
        print('this is your otp ${response}');
        return {
          "success": true,
          "statusCode": response.statusCode,
          "data": jsonDecode(response.body),
        };

      } else {
        // API error response
        return {
          "success": false,
          "statusCode": response.statusCode,
          "error": jsonDecode(response.body),
        };
      }
    } catch (e) {
      // Network/other errors
      return {
        "success": false,
        "statusCode": 500,
        "error": e.toString(),
      };
    }
  }


  //verify otp
  Future<Map<String, dynamic>> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.verifyOtp);
    LoggerUtil.info('POST $url', tag: 'AuthService');

    try {
      final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': "$mobile", 'otp': otp}),
      );
      print(mobile);
      print(otp);
      LoggerUtil.info('Response: ${response.statusCode} ${response.body}', tag: 'AuthService',);
      // Status code handling
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
        // return {
        //
        //   "success": true,
        //   "statusCode": response.statusCode,
        //   "data": jsonDecode(response.body),
        // };
      } else {
        return {
          "success": false,
          "statusCode": response.statusCode,
          "error": jsonDecode(response.body),
        };
      }
    } catch (e) {
      return {
        "success": false,
        "statusCode": 500,
        "error": e.toString(),
      };
    }
  }


  // get user profile
  Future<Map<String, dynamic>?> getUserProfile({required String token}) async {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.getProfile);
    LoggerUtil.info('GET $url', tag: 'ProfileService');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      LoggerUtil.info(
        'Response: ${response.statusCode} ${response.body}',
        tag: 'ProfileService',
      );

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);

        // Check if response has the expected structure
        if (decodedBody is Map<String, dynamic>) {
          return {
            'success': true,
            'statusCode': response.statusCode,
            'data': decodedBody['data'], // This will contain the user profile data
            'message': decodedBody['message'],
          };
        }

        return {
          'success': false,
          'statusCode': response.statusCode,
          'error': 'Invalid response format',
        };
      } else {
        return {
          'success': false,
          'statusCode': response.statusCode,
          'error': jsonDecode(response.body),
        };
      }
    } catch (e) {
      LoggerUtil.error('Profile fetch error: $e', tag: 'ProfileService');
      return {
        'success': false,
        'statusCode': 500,
        'error': e.toString(),
      };
    }
  }

  /// update profile
  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
    File? coverImageFile,
  }) async {
    final url = Uri.parse(ApiConstant.baseUrl + ApiConstant.updateProfile);
    LoggerUtil.info('PUT $url', tag: 'Profile update');

    try {
      final request = http.MultipartRequest('PUT', url);

      request.headers['Authorization'] = 'Bearer $token';

      // Add name field
      request.fields['name'] = name;

      // Add cover image if provided with proper MIME type
      if (coverImageFile != null) {
        // Detect extension
        final ext = coverImageFile.path.split('.').last.toLowerCase();
        final mimeType = ext == 'png' ? 'image/png' : 'image/jpeg';

        request.files.add(
          await http.MultipartFile.fromPath(
            'coverImage',
            coverImageFile.path,
            contentType: MediaType('image', ext == 'png' ? 'png' : 'jpeg'),
          ),
        );

        LoggerUtil.info('Added cover image: ${coverImageFile.path} with MIME type $mimeType', tag: 'Profile update');
      }

      // Send request
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      LoggerUtil.info('Response: ${response.statusCode} $responseBody', tag: 'Profile update');

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody);
        if (data['success'] == true) {
          return {
            'success': true,
            'message': data['message'],
            'user': data['user'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to update profile',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      LoggerUtil.error('Error updating profile: $e', tag: 'Profile update');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }





}