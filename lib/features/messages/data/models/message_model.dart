
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/message.dart';

// Represents a message stored in Cloud Firestore.
class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime createdAt;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  // Converts Firestore data into a MessageModel.
  factory MessageModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return MessageModel(
      id: id,
      conversationId: map['conversationId'] as String,
      senderId: map['senderId'] as String,
      text: map['text'] as String,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  // Converts the model into a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'senderId': senderId,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Converts the data model into a domain entity.
  Message toEntity() {
    return Message(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
      createdAt: createdAt,
    );
  }
}
