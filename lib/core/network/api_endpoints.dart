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
  static Uri vehiclesBetweenStops({
    required String fromStopId,
    required String toStopId,
    bool requireStopOrder = true,
  }) => Uri.parse('$_baseUrl/vehicle').replace(
    queryParameters: {
      'fromStopId': fromStopId,
      'toStopId': toStopId,
      'requireStopOrder': '$requireStopOrder',
    },
  );
  static Uri get gtfsRoutes => Uri.parse('$_baseUrl/gtfs-catalog/routes');
  static Uri gtfsRouteGeometry(String routeId) => Uri.parse(
    '$_baseUrl/gtfs-catalog/routes/${Uri.encodeComponent(routeId)}/geometry',
  );
  static Uri gtfsStops({String? query, bool deduplicate = true}) =>
      Uri.parse('$_baseUrl/gtfs-catalog/stops').replace(
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
          'deduplicate': '$deduplicate',
        },
      );
  static Uri get gtfsStaticStatus =>
      Uri.parse('$_baseUrl/gtfs-catalog/static/status');

  static Uri get aiChat => Uri.parse('$_baseUrl/ai/chat');
  static Uri get aiPlan => Uri.parse('$_baseUrl/ai/plan');

  static Uri get complaints => Uri.parse('$_baseUrl/complaints');

  static Uri myComplaints({int page = 0, int size = 20}) =>
      Uri.parse('$_baseUrl/complaints/my')
          .replace(queryParameters: {'page': '$page', 'size': '$size'});

  static Uri surveys({int page = 0, int size = 20}) =>
      Uri.parse('$_baseUrl/surveys')
          .replace(queryParameters: {'page': '$page', 'size': '$size'});

  static Uri mySurveys({int page = 0, int size = 20}) =>
      Uri.parse('$_baseUrl/surveys/my')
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

  static Uri get outages => Uri.parse('$_baseUrl/outages');

  static Uri get userVehicles => Uri.parse('$_baseUrl/vehicles');
  static Uri userVehicleById(String vehicleId) =>
      Uri.parse('$_baseUrl/vehicles/${Uri.encodeComponent(vehicleId)}');

  static Uri get leocards => Uri.parse('$_baseUrl/leocards');
  static Uri leocardById(String cardId) =>
      Uri.parse('$_baseUrl/leocards/${Uri.encodeComponent(cardId)}');
  static Uri leocardTopups(String cardId) =>
      Uri.parse('$_baseUrl/leocards/${Uri.encodeComponent(cardId)}/topups');

  static Uri finesMy({
    String? status,
    String? type,
    String? licensePlate,
  }) {
    final queryParameters = <String, String>{
      if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
      if (type != null && type.trim().isNotEmpty) 'type': type.trim(),
      if (licensePlate != null && licensePlate.trim().isNotEmpty)
        'licensePlate': licensePlate.trim(),
    };
    final uri = Uri.parse('$_baseUrl/fines/my');
    return queryParameters.isEmpty
        ? uri
        : uri.replace(queryParameters: queryParameters);
  }

  static Uri finesLookup(String number) => Uri.parse(
    '$_baseUrl/fines/lookup',
  ).replace(queryParameters: {'number': number.trim()});

  static Uri fineById(String fineId) =>
      Uri.parse('$_baseUrl/fines/${Uri.encodeComponent(fineId)}');

  static Uri finePay(String fineId) =>
      Uri.parse('$_baseUrl/fines/${Uri.encodeComponent(fineId)}/pay');

  static Uri parkingLots({String? search}) {
    final trimmed = search?.trim();
    final uri = Uri.parse('$_baseUrl/parking/lots');
    return (trimmed != null && trimmed.isNotEmpty)
        ? uri.replace(queryParameters: {'search': trimmed})
        : uri;
  }

  static Uri parkingActiveSessions({String? vehicleId}) {
    final trimmed = vehicleId?.trim();
    final uri = Uri.parse('$_baseUrl/parking/sessions/active');
    return (trimmed != null && trimmed.isNotEmpty)
        ? uri.replace(queryParameters: {'vehicleId': trimmed})
        : uri;
  }

  static Uri get parkingSessionHistory =>
      Uri.parse('$_baseUrl/parking/sessions/history');

  static Uri parkingSessionById(String sessionId) =>
      Uri.parse('$_baseUrl/parking/sessions/${Uri.encodeComponent(sessionId)}');

  static Uri get parkingSessions => Uri.parse('$_baseUrl/parking/sessions');

  static Uri parkingSessionExtend(String sessionId) => Uri.parse(
    '$_baseUrl/parking/sessions/${Uri.encodeComponent(sessionId)}/extend',
  );
}
