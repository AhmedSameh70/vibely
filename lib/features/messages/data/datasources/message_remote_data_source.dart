
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/message_model.dart';

// Handles message operations using Cloud Firestore.
class MessageRemoteDataSource {
  final FirebaseFirestore database;

  MessageRemoteDataSource({
    required this.database,
  });

  // Returns the messages collection for a conversation.
  CollectionReference<Map<String, dynamic>> _messagesCollection(
      String conversationId,
      ) {
    return database
        .collection('conversations')
        .doc(conversationId)
        .collection('messages');
  }

  // Sends a message and updates the conversation preview
  // and recipient unread count atomically.
  Future<void> sendMessage(MessageModel message) async {
    final conversationRef = database
        .collection('conversations')
        .doc(message.conversationId);

    final messageRef = _messagesCollection(
      message.conversationId,
    ).doc();

    // Check authenticated identity.
    final authUid = FirebaseAuth.instance.currentUser?.uid;

    debugPrint('========== AUTH IDENTITY CHECK ==========');
    debugPrint('Firebase Auth UID: $authUid');
    debugPrint('Message Sender ID: ${message.senderId}');
    debugPrint('Are they equal: ${authUid == message.senderId}');
    debugPrint('=========================================');

    await database.runTransaction((transaction) async {
      final conversationSnapshot =
      await transaction.get(conversationRef);

      if (!conversationSnapshot.exists) {
        throw Exception('Conversation does not exist.');
      }

      final conversationData = conversationSnapshot.data()!;

      final participantIds = List<String>.from(
        conversationData['participantIds'] ?? [],
      );

      if (!participantIds.contains(message.senderId)) {
        throw Exception('Sender is not a conversation participant.');
      }

      // Identify the recipient.
      final recipientIds = participantIds
          .where((userId) => userId != message.senderId)
          .toList();

      if (recipientIds.length != 1) {
        throw Exception('Invalid conversation participants.');
      }

      final recipientId = recipientIds.first;

      // Diagnostic information.
      final unreadCounts =
          conversationData['unreadCounts'] as Map? ?? {};

      debugPrint('========== MESSAGE SEND DEBUG ==========');
      debugPrint('Sender: ${message.senderId}');
      debugPrint('Recipient: $recipientId');
      debugPrint('Participants: $participantIds');
      debugPrint('Old unread counts: $unreadCounts');
      debugPrint('Unread count keys: ${unreadCounts.keys.toList()}');
      debugPrint(
        'Conversation document ID: ${conversationRef.id}',
      );
      debugPrint('Message: ${message.text}');
      debugPrint('========================================');

      // Save the new message.
      transaction.set(
        messageRef,
        {
          ...message.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        },
      );

      // Update the conversation preview and recipient unread count.
      transaction.update(conversationRef, {
        'lastMessage': message.text,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastMessageSenderId': message.senderId,
        'unreadCounts.$recipientId': FieldValue.increment(1),
      });
    });
  }

  // Marks messages as read for a specific participant.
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

      // Reset only this user's unread count.
      transaction.update(conversationRef, {
        'unreadCounts.$userId': 0,
      });
    });
  }

  // Watches conversation messages in real time.
  Stream<List<MessageModel>> watchMessages(
      String conversationId,
      ) {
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
