
import 'package:firebase_auth/firebase_auth.dart';

import '../models/auth_user_model.dart';

class AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;

  AuthRemoteDataSource({
    required this.firebaseAuth,
  });

  // Get the currently signed-in user.
  AuthUserModel? get currentUser {
    final user = firebaseAuth.currentUser;

    if (user == null) {
      return null;
    }

    return AuthUserModel.fromFirebaseUser(user);
  }

  // Listen to authentication state changes.
  Stream<AuthUserModel?> get authStateChanges {
    return firebaseAuth.authStateChanges().map((user) {
      if (user == null) {
        return null;
      }

      return AuthUserModel.fromFirebaseUser(user);
    });
  }

  // Sign in an existing user.
  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    return AuthUserModel.fromFirebaseUser(credential.user!);
  }

  // Register a new user.
  Future<AuthUserModel> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    await user.updateDisplayName(displayName.trim());
    await user.reload();

    return AuthUserModel.fromFirebaseUser(
      firebaseAuth.currentUser!,
    );
  }

  // Delete the currently signed-in account.
  Future<void> deleteCurrentUser() async {
    final user = firebaseAuth.currentUser;

    if (user == null) return;

    await user.delete();
  }

  // Sign out the current user.
  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  // Send a password reset email.
  Future<void> sendPasswordResetEmail({
    required String email,
  }) async {
    await firebaseAuth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }
}
