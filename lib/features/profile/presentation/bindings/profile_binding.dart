
import 'package:get/get.dart';
import '../../domain/usecases/get_public_user_by_id_usecase.dart';
import '../../../../core/services/firestore_service.dart';

import '../../data/datasources/user_remote_data_source.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/usecases/get_user_profile_usecase.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Register the Firestore data source.
    Get.lazyPut<UserRemoteDataSource>(
          () => UserRemoteDataSource(
        database: Get.find<FirestoreService>().database,
      ),
    );

    // 2. Register the profile repository.
    Get.lazyPut<UserRepository>(
          () => UserRepositoryImpl(
        remoteDataSource: Get.find<UserRemoteDataSource>(),
      ),
    );

    // 3. Register the profile use case.
    Get.lazyPut<GetUserProfileUseCase>(
          () => GetUserProfileUseCase(
        Get.find<UserRepository>(),
      ),
    );

    // Register the public user profile use case.
    Get.lazyPut<GetPublicUserByIdUseCase>(
          () => GetPublicUserByIdUseCase(
        Get.find<UserRepository>(),
      ),
    );

    // 4. Register the profile controller.
    Get.lazyPut<ProfileController>(
          () => ProfileController(
        getUserProfileUseCase: Get.find<GetUserProfileUseCase>(),
      ),
    );
  }
}
