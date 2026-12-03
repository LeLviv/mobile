import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_endpoints.dart';

class ProfilePhotoService {
  ProfilePhotoService._();

  static Future<({String? username, String? photoUrl})> fetchUserInfo(
    String token,
  ) async {
    try {
      final response = await http.get(
        ApiEndpoints.userInfo,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          return (
            username: data['username'] as String?,
            photoUrl: data['photoUrl'] as String?,
          );
        }
      } else {
        debugPrint('Fetch userinfo failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Fetch userinfo exception: $e');
    }
    return (username: null, photoUrl: null);
  }

  static Future<String?> fetchPhotoUrl(String token) async {
    try {
      final response = await http.get(
        ApiEndpoints.userPhoto,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          return data['photoUrl'] as String?;
        }
      }
      if (response.statusCode != 204) {
        debugPrint('Fetch photo failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Fetch photo exception: $e');
    }
    return null;
  }

  static Future<String?> uploadPhoto(String token, File photo) async {
    try {
      final request = http.MultipartRequest('PUT', ApiEndpoints.userPhoto)
        ..headers['Authorization'] = 'Bearer $token'
        ..files.add(await http.MultipartFile.fromPath('photo', photo.path));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          return data['photoUrl'] as String?;
        }
      } else {
        debugPrint('Upload photo failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Upload photo exception: $e');
    }
    return null;
  }
}
