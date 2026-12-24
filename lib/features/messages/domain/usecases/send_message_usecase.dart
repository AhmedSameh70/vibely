
import '../repositories/message_repository.dart';

// Handles sending a message in a conversation.
class SendMessageUseCase {
  final MessageRepository repository;

  SendMessageUseCase(this.repository);

  Future<void> call({
    required String messageId,
    required String conversationId,
    required String senderId,
    required String text,
  }) {
    return repository.sendMessage(
      messageId: messageId,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
    );
  }
}
