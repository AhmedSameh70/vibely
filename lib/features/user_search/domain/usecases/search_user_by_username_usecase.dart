
import '../entities/public_user.dart';
import '../repositories/user_search_repository.dart';

class SearchUserByUsernameUseCase {
  final UserSearchRepository repository;

  SearchUserByUsernameUseCase(this.repository);

  Future<PublicUser?> call(String username) {
    return repository.searchUserByUsername(username);
  }
}
