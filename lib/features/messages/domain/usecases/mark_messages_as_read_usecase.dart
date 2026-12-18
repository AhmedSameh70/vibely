
import '../repositories/message_repository.dart';

// Marks messages as read for a specific user.
class MarkMessagesAsReadUseCase {
  final MessageRepository repository;

  MarkMessagesAsReadUseCase(this.repository);

  Future<void> call({
    required String conversationId,
    required String userId,
  }) {
    return repository.markAsRead(
      conversationId: conversationId,
      userId: userId,
    );
  }
}
