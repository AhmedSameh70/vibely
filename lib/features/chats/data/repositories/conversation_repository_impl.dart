
import '../../domain/entities/conversation.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/conversation_remote_data_source.dart';

class ConversationRepositoryImpl implements ConversationRepository {
  final ConversationRemoteDataSource remoteDataSource;

  ConversationRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<Conversation> getOrCreateConversation({
    required String currentUserId,
    required String otherUserId,
  }) async {
    final conversationModel =
    await remoteDataSource.getOrCreateConversation(
      currentUserId: currentUserId,
      otherUserId: otherUserId,
    );

    return conversationModel.toEntity();
  }

  @override
  Stream<List<Conversation>> watchUserConversations(String userId) {
    return remoteDataSource
        .watchUserConversations(userId)
        .map((models) {
      return models.map((model) => model.toEntity()).toList();
    });
  }
}
