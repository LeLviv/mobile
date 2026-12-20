import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/payment/payment_http_helper.dart';
import '../models/parking_lot.dart';
import '../models/parking_payment_result.dart';
import '../models/parking_session.dart';
import 'parking_repository.dart';

class ApiParkingRepository implements ParkingRepository {
  static const _badRequestDurationMessage =
      'Тривалість має бути від 15 хв до 24 год';
  static const _startSessionErrors = PaymentHttpErrorConfig(
    badRequestMessage: _badRequestDurationMessage,
    conflictMessage: 'Для цього авто вже є активне паркування',
  );
  static const _extendSessionErrors = PaymentHttpErrorConfig(
    badRequestMessage: _badRequestDurationMessage,
    conflictMessage: 'Можна продовжити лише активне паркування',
  );

  final Future<String?> Function()? tokenProvider;
  final PaymentHttpHelper<ParkingException> _http;

  ApiParkingRepository({http.Client? client, this.tokenProvider})
    : _http = PaymentHttpHelper<ParkingException>(
        client: client,
        tokenProvider: tokenProvider,
        apiName: 'Parking API',
        exceptionFactory: ParkingException.new,
      );

  @override
  Future<List<ParkingLot>> getLots({String? search}) {
    return _http.getList(
      ApiEndpoints.parkingLots(search: search),
      fromJson: ParkingLot.fromJson,
      operation: 'ApiParkingRepository.getLots',
    );
  }

  @override
  Future<List<ParkingSession>> getActiveSessions({String? vehicleId}) {
    return _http.getList(
      ApiEndpoints.parkingActiveSessions(vehicleId: vehicleId),
      fromJson: ParkingSession.fromJson,
      operation: 'ApiParkingRepository.getActiveSessions',
    );
  }

  @override
  Future<List<ParkingSession>> getHistory() {
    return _http.getList(
      ApiEndpoints.parkingSessionHistory,
      fromJson: ParkingSession.fromJson,
      operation: 'ApiParkingRepository.getHistory',
    );
  }

  @override
  Future<ParkingSession> getSessionById(String sessionId) {
    return _http.getObject(
      ApiEndpoints.parkingSessionById(sessionId),
      fromJson: ParkingSession.fromJson,
      operation: 'ApiParkingRepository.getSessionById',
    );
  }

  @override
  Future<ParkingPaymentResult> startSession({
    required String vehicleId,
    required int parkingLotId,
    required int durationMinutes,
  }) {
    return _http.postObject(
      ApiEndpoints.parkingSessions,
      fromJson: ParkingPaymentResult.fromJson,
      operation: 'ApiParkingRepository.startSession',
      errorConfig: _startSessionErrors,
      body: {
        'vehicleId': vehicleId.trim(),
        'parkingLotId': parkingLotId,
        'durationMinutes': durationMinutes,
      },
    );
  }

  @override
  Future<ParkingPaymentResult> extendSession({
    required String sessionId,
    required int additionalMinutes,
  }) {
    return _http.postObject(
      ApiEndpoints.parkingSessionExtend(sessionId),
      fromJson: ParkingPaymentResult.fromJson,
      operation: 'ApiParkingRepository.extendSession',
      errorConfig: _extendSessionErrors,
      body: {'additionalMinutes': additionalMinutes},
    );
  }

  @override
  void dispose() => _http.dispose();
}
