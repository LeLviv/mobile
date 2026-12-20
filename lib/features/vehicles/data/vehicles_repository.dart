import '../models/vehicle.dart';

class VehiclesException implements Exception {
  final String message;
  final int? statusCode;
  final String? rawMessage;

  const VehiclesException(
    this.message, {
    this.statusCode,
    this.rawMessage,
  });

  @override
  String toString() =>
      'VehiclesException(statusCode: $statusCode, message: $message, raw: $rawMessage)';
}

abstract class VehiclesRepository {
  Future<List<Vehicle>> getVehicles();

  Future<Vehicle> addVehicle({
    required String licensePlate,
    String? label,
  });

  Future<void> deleteVehicle(String vehicleId);

  void dispose();
}
