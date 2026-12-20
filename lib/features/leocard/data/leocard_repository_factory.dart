import '../../../core/storage/token_storage.dart';
import 'api_leocard_repository.dart';
import 'leocard_repository.dart';

LeocardRepository createLeocardRepository() {
  return ApiLeocardRepository(tokenProvider: () => TokenStorage().read());
}
