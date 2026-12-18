
import '../../../user_search/domain/entities/public_user.dart';
import '../repositories/user_repository.dart';

// Retrieves a public user profile using their UID.
class GetPublicUserByIdUseCase {
  final UserRepository repository;

  GetPublicUserByIdUseCase(this.repository);

  Future<PublicUser?> call(String uid) {
    return repository.getPublicUserById(uid);
  }
}
