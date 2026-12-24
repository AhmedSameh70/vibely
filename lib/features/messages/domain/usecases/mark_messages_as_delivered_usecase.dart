
import '../repositories/message_repository.dart';

class MarkMessagesAsDeliveredUseCase {
  final MessageRepository repository;

  MarkMessagesAsDeliveredUseCase(this.repository);

  Future<void> call({
    required String conversationId,
    required String userId,
  }) {
    return repository.markMessagesAsDelivered(
      conversationId: conversationId,
      userId: userId,
    );
  }
}
