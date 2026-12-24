
import '../entities/message.dart';

// Defines the contract for message operations.
abstract class MessageRepository {
  // Sends a message using a stable ID.
  Future<void> sendMessage({
    required String messageId,
    required String conversationId,
    required String senderId,
    required String text,
  });

  // Watches messages in real time.
  Stream<List<Message>> watchMessages(String conversationId);

  // Marks incoming messages as delivered.
  Future<void> markMessagesAsDelivered({
    required String conversationId,
    required String userId,
  });

  // Marks incoming messages as read.
  Future<void> markMessagesAsRead({
    required String conversationId,
    required String userId,
  });

  // Resets the current user's conversation unread counter.
  Future<void> markAsRead({
    required String conversationId,
    required String userId,
  });
}
