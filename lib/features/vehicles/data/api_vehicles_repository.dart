import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/payment/payment_http_helper.dart';
import '../models/vehicle.dart';
import 'vehicles_repository.dart';

class ApiVehiclesRepository implements VehiclesRepository {
  static const _addVehicleErrors = PaymentHttpErrorConfig(
    badRequestMessage:
        'Некоректний номер авто або досягнуто ліміт (макс. 10 авто)',
    conflictMessage: 'Авто з таким номером вже додано',
  );

  final Future<String?> Function()? tokenProvider;
  final PaymentHttpHelper<VehiclesException> _http;

  ApiVehiclesRepository({http.Client? client, this.tokenProvider})
    : _http = PaymentHttpHelper<VehiclesException>(
        client: client,
        tokenProvider: tokenProvider,
        apiName: 'Vehicles API',
        exceptionFactory: VehiclesException.new,
      );

  @override
  Future<List<Vehicle>> getVehicles() {
    return _http.getList(
      ApiEndpoints.userVehicles,
      fromJson: Vehicle.fromJson,
      operation: 'ApiVehiclesRepository.getVehicles',
    );
  }

  @override
  Future<Vehicle> addVehicle({required String licensePlate, String? label}) {
    return _http.postObject(
      ApiEndpoints.userVehicles,
      fromJson: Vehicle.fromJson,
      operation: 'ApiVehiclesRepository.addVehicle',
      errorConfig: _addVehicleErrors,
      body: {
        'licensePlate': licensePlate.trim(),
        'label': PaymentHttpHelper.trimmedOrNull(label),
      },
    );
  }

  @override
  Future<void> deleteVehicle(String vehicleId) {
    return _http.delete(
      ApiEndpoints.userVehicleById(vehicleId),
      operation: 'ApiVehiclesRepository.deleteVehicle',
    );
  }

  @override
  void dispose() => _http.dispose();
}
