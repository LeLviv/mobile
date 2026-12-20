import '../models/leocard.dart';
import '../models/leocard_topup_result.dart';

class LeocardException implements Exception {
  final String message;
  final int? statusCode;
  final String? rawMessage;

  const LeocardException(
    this.message, {
    this.statusCode,
    this.rawMessage,
  });

  @override
  String toString() =>
      'LeocardException(statusCode: $statusCode, message: $message, raw: $rawMessage)';
}

abstract class LeocardRepository {
  Future<List<Leocard>> getCards();

  Future<Leocard> addCard({
    required String cardNumber,
    String? label,
  });

  Future<void> deleteCard(String cardId);

  Future<LeocardTopupResult> createTopup({
    required String cardId,
    required int amountKopiyok,
  });

  void dispose();
}
