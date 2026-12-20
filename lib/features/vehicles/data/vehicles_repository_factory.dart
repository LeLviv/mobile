import '../../../core/storage/token_storage.dart';
import 'api_vehicles_repository.dart';
import 'vehicles_repository.dart';

VehiclesRepository createVehiclesRepository() {
  return ApiVehiclesRepository(tokenProvider: () => TokenStorage().read());
}
