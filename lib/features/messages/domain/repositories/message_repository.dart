
import '../entities/message.dart';

// Defines the contract for message operations.
abstract class MessageRepository {
  // Sends a new message in a conversation.
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  });

  // Watches messages in real time.
  Stream<List<Message>> watchMessages(String conversationId);

  // Marks messages as read for a specific user.
  Future<void> markAsRead({
    required String conversationId,
    required String userId,
  });
}
