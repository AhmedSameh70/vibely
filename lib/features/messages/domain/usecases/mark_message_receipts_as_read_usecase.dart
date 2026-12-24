
import '../repositories/message_repository.dart';

class MarkMessageReceiptsAsReadUseCase {
  final MessageRepository repository;

  MarkMessageReceiptsAsReadUseCase(this.repository);

  Future<void> call({
    required String conversationId,
    required String userId,
  }) {
    return repository.markMessagesAsRead(
      conversationId: conversationId,
      userId: userId,
    );
  }
}
