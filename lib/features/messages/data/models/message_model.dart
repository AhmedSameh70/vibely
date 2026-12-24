
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/message.dart';

// Represents a message stored in Cloud Firestore.
class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final DateTime? readAt;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.deliveredAt,
    this.readAt,
  });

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
      deliveredAt: (map['deliveredAt'] as Timestamp?)?.toDate(),
      readAt: (map['readAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'senderId': senderId,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
      'deliveredAt': deliveredAt == null
          ? null
          : Timestamp.fromDate(deliveredAt!),
      'readAt': readAt == null
          ? null
          : Timestamp.fromDate(readAt!),
    };
  }

  Message toEntity() {
    return Message(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
      createdAt: createdAt,
      deliveredAt: deliveredAt,
      readAt: readAt,
    );
  }
}
