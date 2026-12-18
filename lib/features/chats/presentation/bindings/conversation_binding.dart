import '../../../profile/domain/usecases/get_public_user_by_id_usecase.dart';
import 'package:get/get.dart';
import '../controllers/conversation_controller.dart';
import '../../../../core/services/firestore_service.dart';

import '../../data/datasources/conversation_remote_data_source.dart';
import '../../data/repositories/conversation_repository_impl.dart';

import '../../domain/repositories/conversation_repository.dart';
import '../../domain/usecases/get_or_create_conversation_usecase.dart';
import '../../domain/usecases/watch_user_conversations_usecase.dart';

// Registers conversation dependencies for GetX.
class ConversationBinding extends Bindings {
  @override
  void dependencies() {
    // Register the remote data source.
    Get.lazyPut<ConversationRemoteDataSource>(
          () => ConversationRemoteDataSource(
        database: Get.find<FirestoreService>().database,
      ),
    );

    // Register the repository implementation.
    Get.lazyPut<ConversationRepository>(
          () => ConversationRepositoryImpl(
        remoteDataSource: Get.find<ConversationRemoteDataSource>(),
      ),
    );

    // Register the create-or-retrieve conversation use case.
    Get.lazyPut<GetOrCreateConversationUseCase>(
          () => GetOrCreateConversationUseCase(
        Get.find<ConversationRepository>(),
      ),
    );

    // Register the conversation stream use case.
    Get.lazyPut<WatchUserConversationsUseCase>(
          () => WatchUserConversationsUseCase(
        Get.find<ConversationRepository>(),
      ),
    );


    // Register the conversation controller.
    Get.lazyPut<ConversationController>(
          () => ConversationController(
        getOrCreateConversationUseCase:
        Get.find<GetOrCreateConversationUseCase>(),
        watchUserConversationsUseCase:
        Get.find<WatchUserConversationsUseCase>(),
        getPublicUserByIdUseCase:
        Get.find<GetPublicUserByIdUseCase>(),
      ),
    );
  }
}
