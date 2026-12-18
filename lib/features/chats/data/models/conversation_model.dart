
import '../../domain/entities/conversation.dart';

// Represents a conversation stored in Firestore.
class ConversationModel {
  final String id;
  final List<String> participantIds;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastMessageSenderId;
  final Map<String, int> unreadCounts;
  final DateTime createdAt;

  const ConversationModel({
    required this.id,
    required this.participantIds,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageSenderId,
    this.unreadCounts = const {},
    required this.createdAt,
  });

  // Converts Firestore data into a ConversationModel.
  factory ConversationModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    final rawUnreadCounts = Map<String, dynamic>.from(
      map['unreadCounts'] ?? {},
    );

    return ConversationModel(
      id: id,
      participantIds: List<String>.from(
        map['participantIds'] ?? [],
      ),
      lastMessage: map['lastMessage'] as String?,
      lastMessageAt: (map['lastMessageAt'] as dynamic)?.toDate(),
      lastMessageSenderId: map['lastMessageSenderId'] as String?,
      unreadCounts: rawUnreadCounts.map(
            (key, value) => MapEntry(key, (value as num).toInt()),
      ),
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }

  // Converts the model into a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'participantIds': participantIds,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt,
      'lastMessageSenderId': lastMessageSenderId,
      'unreadCounts': unreadCounts,
      'createdAt': createdAt,
    };
  }

  // Converts the data model into a domain entity.
  Conversation toEntity() {
    return Conversation(
      id: id,
      participantIds: participantIds,
      lastMessage: lastMessage,
      lastMessageAt: lastMessageAt,
      lastMessageSenderId: lastMessageSenderId,
      unreadCounts: unreadCounts,
      createdAt: createdAt,
    );
  }
}
