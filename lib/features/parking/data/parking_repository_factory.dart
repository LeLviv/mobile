import '../../../core/storage/token_storage.dart';
import 'api_parking_repository.dart';
import 'parking_repository.dart';

ParkingRepository createParkingRepository() {
  return ApiParkingRepository(tokenProvider: () => TokenStorage().read());
}
