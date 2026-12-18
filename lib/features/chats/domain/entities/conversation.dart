
class Conversation {
  final String id;

  // Users participating in this conversation.
  final List<String> participantIds;

  // Last message preview and its timestamp.
  final String? lastMessage;
  final DateTime? lastMessageAt;

  // User who sent the last message.
  final String? lastMessageSenderId;

  // Unread message count for each participant.
  final Map<String, int> unreadCounts;

  // Conversation creation timestamp.
  final DateTime createdAt;

  const Conversation({
    required this.id,
    required this.participantIds,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageSenderId,
    this.unreadCounts = const {},
    required this.createdAt,
  });
}
