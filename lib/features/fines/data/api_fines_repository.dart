import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/payment/payment_http_helper.dart';
import '../models/fine.dart';
import '../models/fine_payment_result.dart';
import 'fines_repository.dart';

class ApiFinesRepository implements FinesRepository {
  static const _lookupErrors = PaymentHttpErrorConfig(
    badRequestMessage: 'Некоректний номер постанови/штрафу',
    notFoundMessage: 'Штраф за цим номером не знайдено',
  );
  static const _payErrors = PaymentHttpErrorConfig(
    conflictMessage: 'Цей штраф вже оплачено або скасовано',
  );

  final Future<String?> Function()? tokenProvider;
  final PaymentHttpHelper<FinesException> _http;

  ApiFinesRepository({http.Client? client, this.tokenProvider})
    : _http = PaymentHttpHelper<FinesException>(
        client: client,
        tokenProvider: tokenProvider,
        apiName: 'Fines API',
        exceptionFactory: FinesException.new,
      );

  @override
  Future<List<Fine>> getMyFines({
    FineStatus? status,
    FineType? type,
    String? licensePlate,
  }) {
    return _http.getList(
      ApiEndpoints.finesMy(
        status: status?.apiValue,
        type: type?.apiValue,
        licensePlate: licensePlate,
      ),
      fromJson: Fine.fromJson,
      operation: 'ApiFinesRepository.getMyFines',
    );
  }

  @override
  Future<Fine> lookupFineByNumber(String fineNumber) {
    return _http.getObject(
      ApiEndpoints.finesLookup(fineNumber),
      fromJson: Fine.fromJson,
      operation: 'ApiFinesRepository.lookupFineByNumber',
      errorConfig: _lookupErrors,
    );
  }

  @override
  Future<Fine> getFineById(String fineId) {
    return _http.getObject(
      ApiEndpoints.fineById(fineId),
      fromJson: Fine.fromJson,
      operation: 'ApiFinesRepository.getFineById',
    );
  }

  @override
  Future<FinePaymentResult> payFine(String fineId) {
    return _http.postObject(
      ApiEndpoints.finePay(fineId),
      fromJson: FinePaymentResult.fromJson,
      operation: 'ApiFinesRepository.payFine',
      errorConfig: _payErrors,
    );
  }

  @override
  void dispose() => _http.dispose();
}
