
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/conversation_model.dart';

// Handles conversation data operations using Cloud Firestore.
class ConversationRemoteDataSource {
  final FirebaseFirestore database;

  ConversationRemoteDataSource({
    required this.database,
  });

  CollectionReference<Map<String, dynamic>> get _conversationsCollection {
    return database.collection('conversations');
  }

  // Creates a conversation or retrieves the existing one.
  Future<ConversationModel> getOrCreateConversation({
    required String currentUserId,
    required String otherUserId,
  }) async {
    if (currentUserId == otherUserId) {
      throw ArgumentError('Users cannot start a conversation with themselves.');
    }

    // Sort participant IDs to generate a consistent conversation ID.
    final participantIds = [currentUserId, otherUserId]..sort();
    final conversationId = participantIds.join('_');

    final conversationRef = _conversationsCollection.doc(conversationId);

    return database.runTransaction((transaction) async {
      final snapshot = await transaction.get(conversationRef);

      if (snapshot.exists) {
        return ConversationModel.fromMap(snapshot.id, snapshot.data()!);
      }

      final now = DateTime.now();

      final conversation = ConversationModel(
        id: conversationId,
        participantIds: participantIds,
        lastMessageAt: now,
        unreadCounts: {
          for (final userId in participantIds) userId: 0,
        },
        createdAt: now,
      );

      transaction.set(
        conversationRef,
        conversation.toMap(),
      );

      return conversation;
    });
  }


  // Watches all conversations containing the specified user.
  Stream<List<ConversationModel>> watchUserConversations(
      String userId,
      ) {
    return _conversationsCollection
        .where('participantIds', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return ConversationModel.fromMap(
          document.id,
          document.data(),
        );
      }).toList();
    });
  }

}
