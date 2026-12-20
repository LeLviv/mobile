import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/payment/payment_http_helper.dart';
import '../models/leocard.dart';
import '../models/leocard_topup_result.dart';
import 'leocard_repository.dart';

class ApiLeocardRepository implements LeocardRepository {
  static const _addCardErrors = PaymentHttpErrorConfig(
    badRequestMessage: 'Номер картки має містити 8–19 цифр або досягнуто ліміт (макс. 5 карток)',
    conflictMessage: 'Картку з таким номером вже додано',
  );
  static const _topupErrors = PaymentHttpErrorConfig(
    badRequestMessage: 'Сума поповнення має бути від 1 до 10 000 грн',
  );

  final Future<String?> Function()? tokenProvider;
  final PaymentHttpHelper<LeocardException> _http;

  ApiLeocardRepository({http.Client? client, this.tokenProvider})
    : _http = PaymentHttpHelper<LeocardException>(
        client: client,
        tokenProvider: tokenProvider,
        apiName: 'LeoCard API',
        exceptionFactory: LeocardException.new,
      );

  @override
  Future<List<Leocard>> getCards() {
    return _http.getList(
      ApiEndpoints.leocards,
      fromJson: Leocard.fromJson,
      operation: 'ApiLeocardRepository.getCards',
    );
  }

  @override
  Future<Leocard> addCard({required String cardNumber, String? label}) {
    return _http.postObject(
      ApiEndpoints.leocards,
      fromJson: Leocard.fromJson,
      operation: 'ApiLeocardRepository.addCard',
      errorConfig: _addCardErrors,
      body: {
        'cardNumber': cardNumber.trim(),
        'label': PaymentHttpHelper.trimmedOrNull(label),
      },
    );
  }

  @override
  Future<void> deleteCard(String cardId) {
    return _http.delete(
      ApiEndpoints.leocardById(cardId),
      operation: 'ApiLeocardRepository.deleteCard',
    );
  }

  @override
  Future<LeocardTopupResult> createTopup({
    required String cardId,
    required int amountKopiyok,
  }) {
    return _http.postObject(
      ApiEndpoints.leocardTopups(cardId),
      fromJson: LeocardTopupResult.fromJson,
      operation: 'ApiLeocardRepository.createTopup',
      errorConfig: _topupErrors,
      body: {'amountKopiyok': amountKopiyok},
    );
  }

  @override
  void dispose() => _http.dispose();
}
