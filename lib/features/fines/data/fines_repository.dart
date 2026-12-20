import '../models/fine.dart';
import '../models/fine_payment_result.dart';

class FinesException implements Exception {
  final String message;
  final int? statusCode;
  final String? rawMessage;

  const FinesException(
    this.message, {
    this.statusCode,
    this.rawMessage,
  });

  @override
  String toString() =>
      'FinesException(statusCode: $statusCode, message: $message, raw: $rawMessage)';
}

abstract class FinesRepository {
  Future<List<Fine>> getMyFines({
    FineStatus? status,
    FineType? type,
    String? licensePlate,
  });

  Future<Fine> lookupFineByNumber(String fineNumber);

  Future<Fine> getFineById(String fineId);

  Future<FinePaymentResult> payFine(String fineId);

  void dispose();
}
