
import '../entities/message.dart';
import '../repositories/message_repository.dart';

// Watches messages in a conversation in real time.
class WatchMessagesUseCase {
  final MessageRepository repository;

  WatchMessagesUseCase(this.repository);

  Stream<List<Message>> call(String conversationId) {
    return repository.watchMessages(conversationId);
  }
}
