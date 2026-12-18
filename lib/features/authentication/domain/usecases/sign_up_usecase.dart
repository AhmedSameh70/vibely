
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository repository;

  SignUpUseCase(this.repository);

  Future<AuthUser> call({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) {
    return repository.signUp(
      email: email,
      password: password,
      displayName: displayName,
      username: username,
    );
  }
}
