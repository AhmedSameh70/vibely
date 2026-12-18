
import '../entities/user.dart';
import '../repositories/user_repository.dart';

/// Retrieves a user's profile using their unique ID.
class GetUserProfileUseCase {
  final UserRepository repository;

  GetUserProfileUseCase(this.repository);

  Future<User?> call(String uid) {
    return repository.getUserById(uid);
  }
}
