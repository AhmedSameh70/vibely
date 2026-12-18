
import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

// Handles creating or retrieving a one-to-one conversation.
class GetOrCreateConversationUseCase {
  final ConversationRepository repository;

  GetOrCreateConversationUseCase(this.repository);

  Future<Conversation> call({
    required String currentUserId,
    required String otherUserId,
  }) {
    return repository.getOrCreateConversation(
      currentUserId: currentUserId,
      otherUserId: otherUserId,
    );
  }
}
