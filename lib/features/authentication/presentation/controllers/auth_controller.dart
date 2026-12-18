
import 'dart:async';

import 'package:get/get.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/usecases/password_reset_usecase.dart';

class AuthController extends GetxController {
  final SignInUseCase signInUseCase;
  final SignUpUseCase signUpUseCase;
  final SignOutUseCase signOutUseCase;
  final PasswordResetUseCase passwordResetUseCase;
  final AuthRepository authRepository;

  AuthController({
    required this.signInUseCase,
    required this.signUpUseCase,
    required this.signOutUseCase,
    required this.passwordResetUseCase,
    required this.authRepository,
  });

  final RxBool isLoading = false.obs;
  final Rxn<AuthUser> currentUser = Rxn<AuthUser>();
  final RxnString errorMessage = RxnString();

  StreamSubscription<AuthUser?>? _authSubscription;

  @override
  void onInit() {
    super.onInit();

    // Restore the currently signed-in user.
    currentUser.value = authRepository.currentUser;

    // Keep the controller synchronized with Firebase.
    _authSubscription = authRepository.authStateChanges.listen((user) {
      currentUser.value = user;
    });
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final user = await signInUseCase(
        email: email,
        password: password,
      );

      currentUser.value = user;
      return true;
    } catch (error) {
      errorMessage.value = error.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }


  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final user = await signUpUseCase(
        email: email,
        password: password,
        displayName: displayName,
        username: username,
      );

      currentUser.value = user;
      return true;
    } catch (error) {
      errorMessage.value = error.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }


  Future<bool> signOut() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      await signOutUseCase();
      currentUser.value = null;

      return true;
    } catch (error) {
      errorMessage.value = error.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> resetPassword({required String email}) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      await passwordResetUseCase(email: email);
      return true;
    } catch (error) {
      errorMessage.value = error.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
