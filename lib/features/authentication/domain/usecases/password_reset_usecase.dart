
import '../repositories/auth_repository.dart';

class PasswordResetUseCase {
  final AuthRepository repository;

  PasswordResetUseCase(this.repository);

  Future<void> call({
    required String email,
  }) {
    return repository.sendPasswordResetEmail(
      email: email,
    );
  }
}
