import '../config/app_config.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static String get _baseUrl => AppConfig.apiBaseUrl;

  static Uri get authenticate => Uri.parse('$_baseUrl/auth/authenticate');
  static Uri get register => Uri.parse('$_baseUrl/auth/register');

  static Uri get username => Uri.parse('$_baseUrl/userInfo/username');
  static Uri get userInfo => Uri.parse('$_baseUrl/userinfo');
  static Uri get userPhoto => Uri.parse('$_baseUrl/userinfo/photo');

  static Uri weatherDaily(String region) =>
      Uri.parse('$_baseUrl/weather/daily')
          .replace(queryParameters: {'region': region});

  static Uri weatherHourly(String region) =>
      Uri.parse('$_baseUrl/weather/hourly')
          .replace(queryParameters: {'region': region});

  static Uri get airRaidStatus => Uri.parse('$_baseUrl/air-raid');

  static Uri get vehicles => Uri.parse('$_baseUrl/vehicle');
  static Uri get gtfsRoutes => Uri.parse('$_baseUrl/gtfs-catalog/routes');

  static Uri get aiChat => Uri.parse('$_baseUrl/ai/chat');
  static Uri get aiPlan => Uri.parse('$_baseUrl/ai/plan');

  static Uri get complaints => Uri.parse('$_baseUrl/complaints');

  static Uri surveys({int page = 0, int size = 20}) =>
      Uri.parse('$_baseUrl/surveys')
          .replace(queryParameters: {'page': '$page', 'size': '$size'});

  static Uri surveyVote(int surveyId) =>
      Uri.parse('$_baseUrl/surveys/$surveyId/vote');

  static Uri events({
    int page = 0,
    int size = 50,
    bool freeOnly = false,
    bool upcomingOnly = false,
  }) => Uri.parse('$_baseUrl/events').replace(
    queryParameters: {
      'page': '$page',
      'size': '$size',
      'freeOnly': '$freeOnly',
      'upcomingOnly': '$upcomingOnly',
    },
  );

  static Uri eventById(String id) => Uri.parse('$_baseUrl/events/$id');
}
