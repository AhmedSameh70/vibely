
import 'package:get/get.dart';
import '../controllers/user_search_controller.dart';
import '../../../../core/services/firestore_service.dart';

import '../../data/datasources/user_search_remote_data_source.dart';
import '../../data/repositories/user_search_repository_impl.dart';
import '../../domain/repositories/user_search_repository.dart';
import '../../domain/usecases/search_user_by_username_usecase.dart';

class UserSearchBinding extends Bindings {
  @override
  void dependencies() {
    // Register the remote data source.
    Get.lazyPut<UserSearchRemoteDataSource>(
          () => UserSearchRemoteDataSource(
        database: Get.find<FirestoreService>().database,
      ),
    );

    // Register the repository implementation.
    Get.lazyPut<UserSearchRepository>(
          () => UserSearchRepositoryImpl(
        remoteDataSource: Get.find<UserSearchRemoteDataSource>(),
      ),
    );

    // Register the search use case.
    Get.lazyPut<SearchUserByUsernameUseCase>(
          () => SearchUserByUsernameUseCase(
        Get.find<UserSearchRepository>(),
      ),
    );


    // Register the search controller.
    Get.lazyPut<UserSearchController>(
          () => UserSearchController(
        searchUserByUsernameUseCase:
        Get.find<SearchUserByUsernameUseCase>(),
      ),
    );
  }
}
