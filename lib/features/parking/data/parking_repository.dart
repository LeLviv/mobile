import '../models/parking_lot.dart';
import '../models/parking_payment_result.dart';
import '../models/parking_session.dart';

class ParkingException implements Exception {
  final String message;
  final int? statusCode;
  final String? rawMessage;

  const ParkingException(
    this.message, {
    this.statusCode,
    this.rawMessage,
  });

  @override
  String toString() =>
      'ParkingException(statusCode: $statusCode, message: $message, raw: $rawMessage)';
}

abstract class ParkingRepository {
  Future<List<ParkingLot>> getLots({String? search});

  Future<List<ParkingSession>> getActiveSessions({String? vehicleId});

  Future<List<ParkingSession>> getHistory();

  Future<ParkingSession> getSessionById(String sessionId);

  Future<ParkingPaymentResult> startSession({
    required String vehicleId,
    required int parkingLotId,
    required int durationMinutes,
  });

  Future<ParkingPaymentResult> extendSession({
    required String sessionId,
    required int additionalMinutes,
  });

  void dispose();
}
