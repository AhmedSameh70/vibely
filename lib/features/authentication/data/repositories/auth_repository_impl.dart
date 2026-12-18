
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

import '../../../profile/data/datasources/user_remote_data_source.dart';
import '../../../profile/data/models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final UserRemoteDataSource userRemoteDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.userRemoteDataSource,
  });

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) {
    return remoteDataSource.signIn(
      email: email,
      password: password,
    );
  }


  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    // Create the account in Firebase Authentication.
    final user = await remoteDataSource.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );

    try {
      // Normalize the username.
      final normalizedUsername = username.trim().toLowerCase();

      // Build the user's Firestore profile.
      final userModel = UserModel(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoUrl,
        username: normalizedUsername,
        createdAt: DateTime.now(),
      );

      // Reserve the username and save the profile atomically.
      await userRemoteDataSource.registerUserWithUsername(userModel);

      return user;
    } catch (error) {
      // Roll back the newly created Authentication account.
      try {
        await remoteDataSource.deleteCurrentUser();
      } catch (cleanupError) {
        // Preserve the original registration error.
      }

      rethrow;
    }
  }


  @override
  Future<void> signOut() => remoteDataSource.signOut();

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
  }) =>
      remoteDataSource.sendPasswordResetEmail(email: email);

  @override
  AuthUser? get currentUser => remoteDataSource.currentUser;

  @override
  Stream<AuthUser?> get authStateChanges =>
      remoteDataSource.authStateChanges;
}
