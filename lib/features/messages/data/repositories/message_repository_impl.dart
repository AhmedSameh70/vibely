
import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';

import '../datasources/message_remote_data_source.dart';
import '../models/message_model.dart';

// Implements message operations using the remote data source.
class MessageRepositoryImpl implements MessageRepository {
  final MessageRemoteDataSource remoteDataSource;

  MessageRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<void> sendMessage({
    required String messageId,
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    final message = MessageModel(
      id: messageId,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
      createdAt: DateTime.now(),
    );

    await remoteDataSource.sendMessage(message);
  }

  @override
  Stream<List<Message>> watchMessages(String conversationId) {
    return remoteDataSource.watchMessages(conversationId).map((models) {
      return models.map((model) => model.toEntity()).toList();
    });
  }

  @override
  Future<void> markMessagesAsDelivered({
    required String conversationId,
    required String userId,
  }) {
    return remoteDataSource.markMessagesAsDelivered(
      conversationId: conversationId,
      userId: userId,
    );
  }

  @override
  Future<void> markMessagesAsRead({
    required String conversationId,
    required String userId,
  }) {
    return remoteDataSource.markMessagesAsRead(
      conversationId: conversationId,
      userId: userId,
    );
  }

  @override
  Future<void> markAsRead({
    required String conversationId,
    required String userId,
  }) {
    return remoteDataSource.markAsRead(
      conversationId: conversationId,
      userId: userId,
    );
  }
}
