import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../localization/locale_controller.dart';
import 'api_endpoints.dart';

class SurveyOptionModel {
  final int position;
  final String option;
  final int votesCount;

  const SurveyOptionModel({
    required this.position,
    required this.option,
    required this.votesCount,
  });

  factory SurveyOptionModel.fromJson(Map<String, dynamic> json) {
    return SurveyOptionModel(
      position: (json['position'] as num?)?.toInt() ?? 0,
      option: (json['option'] as String?) ?? '',
      votesCount: (json['votesCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class SurveyModel {
  final int id;
  final String title;
  final String question;
  final String status;
  final List<SurveyOptionModel> options;

  const SurveyModel({
    required this.id,
    required this.title,
    required this.question,
    required this.status,
    required this.options,
  });

  factory SurveyModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List<dynamic>? ?? const [];
    return SurveyModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      question: (json['question'] as String?) ?? '',
      status: (json['surveyStatus'] as String?) ?? '',
      options: rawOptions
          .whereType<Map<String, dynamic>>()
          .map(SurveyOptionModel.fromJson)
          .toList(),
    );
  }
}

class SurveysService {
  SurveysService._();

  static const Duration _timeout = Duration(seconds: 12);

  static Future<({List<SurveyModel> items, String? error})> fetchSurveys(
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
            ApiEndpoints.surveys(page: page, size: size),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_timeout);

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final content = decoded['content'] as List<dynamic>? ?? const [];
          final items = content
              .whereType<Map<String, dynamic>>()
              .map(SurveyModel.fromJson)
              .toList();
          return (items: items, error: null);
        }
      }
      debugPrint('Fetch surveys failed: ${response.statusCode}');
      return (
        items: const <SurveyModel>[],
        error: LocaleController.instance.isEnglish
            ? 'Server error (${response.statusCode})'
            : 'Помилка сервера (${response.statusCode})',
      );
    } catch (e) {
      debugPrint('Fetch surveys exception: $e');
      return (
        items: const <SurveyModel>[],
        error: LocaleController.instance.isEnglish
            ? 'Failed to load surveys'
            : 'Не вдалося завантажити опитування',
      );
    } finally {
      if (ownsClient) httpClient.close();
    }
  }

  static Future<({bool success, String? error})> vote({
    required String token,
    required int surveyId,
    required int choice,
    http.Client? client,
  }) async {
    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .post(
            ApiEndpoints.surveyVote(surveyId),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'choice': choice}),
          )
          .timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return (success: true, error: null);
      }
      debugPrint('Vote failed: ${response.statusCode} ${response.body}');
      return (
        success: false,
        error: LocaleController.instance.isEnglish
            ? 'Failed to submit vote (${response.statusCode})'
            : 'Не вдалося проголосувати (${response.statusCode})',
      );
    } catch (e) {
      debugPrint('Vote exception: $e');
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
