
import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

// Watches conversations belonging to a specific user.
class WatchUserConversationsUseCase {
  final ConversationRepository repository;

  WatchUserConversationsUseCase(this.repository);

  Stream<List<Conversation>> call(String userId) {
    return repository.watchUserConversations(userId);
  }
}
