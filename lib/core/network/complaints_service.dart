import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../localization/locale_controller.dart';
import 'api_endpoints.dart';

class ComplaintsService {
  ComplaintsService._();

  static const Duration _timeout = Duration(seconds: 15);

  /// Submits a user complaint to `POST /api/v1/complaints`.
  static Future<({bool success, String? error})> submitComplaint({
    required String token,
    required String complain,
    required double latitude,
    required double longitude,
    File? photo,
    http.Client? client,
  }) async {
    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final request = http.MultipartRequest('POST', ApiEndpoints.complaints)
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['complaint'] = complain
        ..fields['latitude'] = latitude.toString()
        ..fields['longitude'] = longitude.toString();

      if (photo != null) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', photo.path),
        );
      }

      final streamed = await httpClient.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return (success: true, error: null);
      }

      debugPrint(
        'Submit complaint failed: ${response.statusCode} ${response.body}',
      );
      return (
        success: false,
        error: LocaleController.instance.isEnglish
            ? 'Server error (${response.statusCode})'
            : 'Помилка сервера (${response.statusCode})',
      );
    } catch (e) {
      debugPrint('Submit complaint exception: $e');
      return (
        success: false,
        error: LocaleController.instance.isEnglish
            ? 'Failed to connect to the server'
            : "Не вдалося з'єднатися з сервером",
      );
    } finally {
      if (ownsClient) httpClient.close();
    }
  }
}
