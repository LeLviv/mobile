import '../config/app_config.dart';
import '../payment/payment_http_helper.dart';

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

  static Uri get userVehicles =>
      PaymentHttpHelper.buildUri(_baseUrl, '/vehicles');
  static Uri userVehicleById(String vehicleId) => PaymentHttpHelper.buildUri(
    _baseUrl,
    '/vehicles/${Uri.encodeComponent(vehicleId)}',
  );

  static Uri get leocards => PaymentHttpHelper.buildUri(_baseUrl, '/leocards');
  static Uri leocardById(String cardId) => PaymentHttpHelper.buildUri(
    _baseUrl,
    '/leocards/${Uri.encodeComponent(cardId)}',
  );
  static Uri leocardTopups(String cardId) => PaymentHttpHelper.buildUri(
    _baseUrl,
    '/leocards/${Uri.encodeComponent(cardId)}/topups',
  );

  static Uri finesMy({String? status, String? type, String? licensePlate}) =>
      PaymentHttpHelper.buildUri(
        _baseUrl,
        '/fines/my',
        queryParameters: {
          'status': status,
          'type': type,
          'licensePlate': licensePlate,
        },
      );

  static Uri finesLookup(String number) =>
      Uri.parse('$_baseUrl/fines/lookup')
          .replace(queryParameters: {'number': number.trim()});

  static Uri fineById(String fineId) => PaymentHttpHelper.buildUri(
    _baseUrl,
    '/fines/${Uri.encodeComponent(fineId)}',
  );

  static Uri finePay(String fineId) => PaymentHttpHelper.buildUri(
    _baseUrl,
    '/fines/${Uri.encodeComponent(fineId)}/pay',
  );

  static Uri parkingLots({String? search}) => PaymentHttpHelper.buildUri(
    _baseUrl,
    '/parking/lots',
    queryParameters: {'search': search},
  );

  static Uri parkingActiveSessions({String? vehicleId}) =>
      PaymentHttpHelper.buildUri(
        _baseUrl,
        '/parking/sessions/active',
        queryParameters: {'vehicleId': vehicleId},
      );

  static Uri get parkingSessionHistory =>
      PaymentHttpHelper.buildUri(_baseUrl, '/parking/sessions/history');

  static Uri parkingSessionById(String sessionId) => PaymentHttpHelper.buildUri(
    _baseUrl,
    '/parking/sessions/${Uri.encodeComponent(sessionId)}',
  );

  static Uri get parkingSessions =>
      PaymentHttpHelper.buildUri(_baseUrl, '/parking/sessions');

  static Uri parkingSessionExtend(String sessionId) =>
      PaymentHttpHelper.buildUri(
        _baseUrl,
        '/parking/sessions/${Uri.encodeComponent(sessionId)}/extend',
      );
}
