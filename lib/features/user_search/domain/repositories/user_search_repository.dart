import '../entities/public_user.dart';

abstract class UserSearchRepository {
  // Find a user's public profile using their username.
  Future<PublicUser?> searchUserByUsername(String username);
}