import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../localization/locale_controller.dart';
import 'api_endpoints.dart';

class ComplaintModel {
  final int id;
  final String? title;
  final String complaint;
  final String status;
  final DateTime? createdAt;
  final double? latitude;
  final double? longitude;
  final String? photoUrl;

  const ComplaintModel({
    required this.id,
    this.title,
    required this.complaint,
    required this.status,
    this.createdAt,
    this.latitude,
    this.longitude,
    this.photoUrl,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['createdAt'] as String?;
    return ComplaintModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title:
          (json['title'] as String?) ??
          (json['topic'] as String?) ??
          (json['subject'] as String?) ??
          (json['theme'] as String?),
      complaint:
          (json['problem'] as String?) ??
          (json['complaint'] as String?) ??
          (json['complain'] as String?) ??
          (json['description'] as String?) ??
          '',
      status:
          (json['status'] as String?) ??
          (json['complaintStatus'] as String?) ??
          '',
      createdAt: rawDate != null ? DateTime.tryParse(rawDate) : null,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      photoUrl: (json['photoPath'] as String?) ?? (json['photoUrl'] as String?),
    );
  }
}

class ComplaintsService {
  ComplaintsService._();

  static const Duration _timeout = Duration(seconds: 15);

  static Future<({List<ComplaintModel> items, String? error})>
  fetchMyComplaints(
    String token, {
    int page = 0,
    int size = 20,
    http.Client? client,
  }) async {
    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(
            ApiEndpoints.myComplaints(page: page, size: size),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_timeout);

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final content = decoded['content'] as List<dynamic>? ?? const [];
          final items = content
              .whereType<Map<String, dynamic>>()
              .map(ComplaintModel.fromJson)
              .toList();
          return (items: items, error: null);
        }
      }

      debugPrint('Fetch my complaints failed: ${response.statusCode}');
      return (
        items: const <ComplaintModel>[],
        error: LocaleController.instance.isEnglish
            ? 'Server error (${response.statusCode})'
            : 'Помилка сервера (${response.statusCode})',
      );
    } catch (e) {
      debugPrint('Fetch my complaints exception: $e');
      return (
        items: const <ComplaintModel>[],
        error: LocaleController.instance.isEnglish
            ? 'Failed to load complaints history'
            : 'Не вдалося завантажити історію скарг',
      );
    } finally {
      if (ownsClient) httpClient.close();
    }
  }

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
