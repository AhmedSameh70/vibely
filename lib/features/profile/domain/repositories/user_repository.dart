
import '../entities/user.dart';
import '../../../user_search/domain/entities/public_user.dart';

// Defines the contract for user profile operations.
abstract class UserRepository {
  // Retrieves a private user profile using their Firebase UID.
  Future<User?> getUserById(String uid);

  // Retrieves a public user profile using their Firebase UID.
  Future<PublicUser?> getPublicUserById(String uid);
}
