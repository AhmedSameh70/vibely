
import 'package:get/get.dart';

import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/pending_message_storage.dart';

import '../../data/datasources/message_remote_data_source.dart';
import '../../data/repositories/message_repository_impl.dart';

import '../../domain/repositories/message_repository.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/watch_messages_usecase.dart';
import '../../domain/usecases/mark_messages_as_read_usecase.dart';
import '../../domain/usecases/mark_messages_as_delivered_usecase.dart';
import '../../domain/usecases/mark_message_receipts_as_read_usecase.dart';

import '../controllers/message_controller.dart';

class MessageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MessageRemoteDataSource>(
          () => MessageRemoteDataSource(
        database: Get.find<FirestoreService>().database,
      ),
    );

    Get.lazyPut<MessageRepository>(
          () => MessageRepositoryImpl(
        remoteDataSource: Get.find<MessageRemoteDataSource>(),
      ),
    );

    Get.lazyPut<SendMessageUseCase>(
          () => SendMessageUseCase(Get.find<MessageRepository>()),
    );

    Get.lazyPut<WatchMessagesUseCase>(
          () => WatchMessagesUseCase(Get.find<MessageRepository>()),
    );

    Get.lazyPut<MarkMessagesAsReadUseCase>(
          () => MarkMessagesAsReadUseCase(Get.find<MessageRepository>()),
    );

    Get.lazyPut<MarkMessagesAsDeliveredUseCase>(
          () => MarkMessagesAsDeliveredUseCase(Get.find<MessageRepository>()),
    );

    Get.lazyPut<MarkMessageReceiptsAsReadUseCase>(
          () => MarkMessageReceiptsAsReadUseCase(Get.find<MessageRepository>()),
    );

    Get.lazyPut<PendingMessageStorage>(
          () => PendingMessageStorage(),
    );

    Get.lazyPut<MessageController>(
          () => MessageController(
        sendMessageUseCase: Get.find<SendMessageUseCase>(),
        watchMessagesUseCase: Get.find<WatchMessagesUseCase>(),
        markMessagesAsReadUseCase:
        Get.find<MarkMessagesAsReadUseCase>(),
        markMessagesAsDeliveredUseCase:
        Get.find<MarkMessagesAsDeliveredUseCase>(),
        markMessageReceiptsAsReadUseCase:
        Get.find<MarkMessageReceiptsAsReadUseCase>(),
        pendingMessageStorage: Get.find<PendingMessageStorage>(),
      ),
    );
  }
}
