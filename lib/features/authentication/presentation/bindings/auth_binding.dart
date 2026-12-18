
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../../core/services/firestore_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/usecases/password_reset_usecase.dart';
import '../controllers/auth_controller.dart';

// Profile feature dependencies.
import '../../../profile/data/datasources/user_remote_data_source.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Firebase Authentication instance.
    Get.lazyPut<FirebaseAuth>(
          () => FirebaseAuth.instance,
    );

    // 2. Authentication remote data source.
    Get.lazyPut<AuthRemoteDataSource>(
          () => AuthRemoteDataSource(
        firebaseAuth: Get.find<FirebaseAuth>(),
      ),
    );

    // 3. User remote data source for Firestore operations.
    Get.lazyPut<UserRemoteDataSource>(
          () => UserRemoteDataSource(
            database: Get.find<FirestoreService>().database,
      ),
    );

    // 4. Authentication repository.
    Get.lazyPut<AuthRepository>(
          () => AuthRepositoryImpl(
            remoteDataSource: Get.find<AuthRemoteDataSource>(),
            userRemoteDataSource: Get.find<UserRemoteDataSource>(),
      ),
    );

    // 5. Authentication use cases.
    Get.lazyPut(
          () => SignInUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut(
          () => SignUpUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut(
          () => SignOutUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut(
          () => PasswordResetUseCase(Get.find<AuthRepository>()),
    );

    // 6. Register AuthController permanently.
    Get.put<AuthController>(
      AuthController(
        signInUseCase: Get.find<SignInUseCase>(),
        signUpUseCase: Get.find<SignUpUseCase>(),
        signOutUseCase: Get.find<SignOutUseCase>(),
        passwordResetUseCase: Get.find<PasswordResetUseCase>(),
        authRepository: Get.find<AuthRepository>(),
      ),
      permanent: true,
    );
  }
}
