
import '../entities/conversation.dart';

// Defines the contract for conversation operations.
abstract class ConversationRepository {
  // Creates a conversation or returns an existing one.
  Future<Conversation> getOrCreateConversation({
    required String currentUserId,
    required String otherUserId,
  });

  // Retrieves all conversations belonging to a user.
  Stream<List<Conversation>> watchUserConversations(String userId);
}
