import '../../../core/storage/token_storage.dart';
import 'api_fines_repository.dart';
import 'fines_repository.dart';

FinesRepository createFinesRepository() {
  return ApiFinesRepository(tokenProvider: () => TokenStorage().read());
}
