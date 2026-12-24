
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/message_model.dart';

// Handles message operations using Cloud Firestore.
class MessageRemoteDataSource {
  final FirebaseFirestore database;

  MessageRemoteDataSource({required this.database});

  CollectionReference<Map<String, dynamic>> _messagesCollection(
      String conversationId,
      ) {
    return database
        .collection('conversations')
        .doc(conversationId)
        .collection('messages');
  }

  // Sends a message using a stable ID and prevents duplicate writes.
  Future<void> sendMessage(MessageModel message) async {
    if (message.id.isEmpty) {
      throw Exception('Message ID cannot be empty.');
    }

    final conversationRef = database
        .collection('conversations')
        .doc(message.conversationId);

    final messageRef = _messagesCollection(
      message.conversationId,
    ).doc(message.id);

    await database.runTransaction((transaction) async {
      final conversationSnapshot =
      await transaction.get(conversationRef);

      final messageSnapshot =
      await transaction.get(messageRef);

      if (!conversationSnapshot.exists) {
        throw Exception('Conversation does not exist.');
      }

      if (messageSnapshot.exists) {
        return;
      }

      final conversationData = conversationSnapshot.data()!;

      final participantIds = List<String>.from(
        conversationData['participantIds'] ?? [],
      );

      if (!participantIds.contains(message.senderId)) {
        throw Exception('Sender is not a conversation participant.');
      }

      final recipientIds = participantIds
          .where((userId) => userId != message.senderId)
          .toList();

      if (recipientIds.length != 1) {
        throw Exception('Invalid conversation participants.');
      }

      final recipientId = recipientIds.first;

      transaction.set(
        messageRef,
        {
          ...message.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
          'deliveredAt': null,
          'readAt': null,
        },
      );

      transaction.update(conversationRef, {
        'lastMessage': message.text,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastMessageSenderId': message.senderId,
        'unreadCounts.$recipientId': FieldValue.increment(1),
      });
    });
  }

  // Marks incoming messages as delivered.
  Future<void> markMessagesAsDelivered({
    required String conversationId,
    required String userId,
  }) async {
    final messagesSnapshot = await _messagesCollection(conversationId)
        .where('senderId', isNotEqualTo: userId)
        .get();

    final pendingMessages = messagesSnapshot.docs.where((document) {
      return document.data()['deliveredAt'] == null;
    }).toList();

    await _updateMessagesInBatches(
      pendingMessages,
          (batch, document) {
        batch.update(document.reference, {
          'deliveredAt': FieldValue.serverTimestamp(),
        });
      },
    );
  }

  // Marks incoming messages as read.
  Future<void> markMessagesAsRead({
    required String conversationId,
    required String userId,
  }) async {
    final messagesSnapshot = await _messagesCollection(conversationId)
        .where('senderId', isNotEqualTo: userId)
        .get();

    final unreadMessages = messagesSnapshot.docs.where((document) {
      return document.data()['readAt'] == null;
    }).toList();

    await _updateMessagesInBatches(
      unreadMessages,
          (batch, document) {
        final data = document.data();

        batch.update(document.reference, {
          if (data['deliveredAt'] == null)
            'deliveredAt': FieldValue.serverTimestamp(),
          'readAt': FieldValue.serverTimestamp(),
        });
      },
    );
  }

  // Splits large updates into safe Firestore batches.
  Future<void> _updateMessagesInBatches(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
      void Function(
          WriteBatch batch,
          QueryDocumentSnapshot<Map<String, dynamic>> document,
          ) update,
      ) async {
    const batchSize = 450;

    for (var i = 0; i < documents.length; i += batchSize) {
      final batch = database.batch();

      final end = (i + batchSize < documents.length)
          ? i + batchSize
          : documents.length;

      for (final document in documents.sublist(i, end)) {
        update(batch, document);
      }

      await batch.commit();
    }
  }

  // Resets the current user's unread conversation count.
  Future<void> markAsRead({
    required String conversationId,
    required String userId,
  }) async {
    final conversationRef = database
        .collection('conversations')
        .doc(conversationId);

    await database.runTransaction((transaction) async {
      final snapshot = await transaction.get(conversationRef);

      if (!snapshot.exists) {
        throw Exception('Conversation does not exist.');
      }

      final conversationData = snapshot.data()!;

      final participantIds = List<String>.from(
        conversationData['participantIds'] ?? [],
      );

      if (!participantIds.contains(userId)) {
        throw Exception('User is not a conversation participant.');
      }

      transaction.update(conversationRef, {
        'unreadCounts.$userId': 0,
      });
    });
  }

  // Watches conversation messages in real time.
  Stream<List<MessageModel>> watchMessages(String conversationId) {
    return _messagesCollection(conversationId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return MessageModel.fromMap(
          document.id,
          document.data(),
        );
      }).toList();
    });
  }
}
