
import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/pending_message_storage.dart';

import '../../domain/entities/message.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/watch_messages_usecase.dart';
import '../../domain/usecases/mark_messages_as_read_usecase.dart';
import '../../domain/usecases/mark_messages_as_delivered_usecase.dart';
import '../../domain/usecases/mark_message_receipts_as_read_usecase.dart';

enum PendingMessageStatus {
  sending,
  failed,
}

class PendingMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final PendingMessageStatus status;

  const PendingMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.createdAt,
    required this.status,
  });

  PendingMessage copyWith({
    PendingMessageStatus? status,
  }) {
    return PendingMessage(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
    };
  }

  factory PendingMessage.fromMap(Map<String, dynamic> map) {
    return PendingMessage(
      id: map['id'] as String,
      conversationId: map['conversationId'] as String,
      senderId: map['senderId'] as String,
      text: map['text'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      // An interrupted sending operation must be retried manually.
      status: PendingMessageStatus.failed,
    );
  }
}

class MessageController extends GetxController {
  final SendMessageUseCase sendMessageUseCase;
  final WatchMessagesUseCase watchMessagesUseCase;
  final MarkMessagesAsReadUseCase markMessagesAsReadUseCase;
  final MarkMessagesAsDeliveredUseCase markMessagesAsDeliveredUseCase;
  final MarkMessageReceiptsAsReadUseCase
  markMessageReceiptsAsReadUseCase;
  final PendingMessageStorage pendingMessageStorage;

  MessageController({
    required this.sendMessageUseCase,
    required this.watchMessagesUseCase,
    required this.markMessagesAsReadUseCase,
    required this.markMessagesAsDeliveredUseCase,
    required this.markMessageReceiptsAsReadUseCase,
    required this.pendingMessageStorage,
  });

  final RxList<Message> messages = <Message>[].obs;
  final RxList<PendingMessage> pendingMessages =
      <PendingMessage>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;

  final RxnString errorMessage = RxnString();

  StreamSubscription<List<Message>>? _messagesSubscription;

  bool _isUpdatingReceipts = false;
  bool _isRestoringPendingMessages = false;

  String? _activeUserId;
  String? _activeConversationId;

  Future<void> _restorePendingMessages({
    required String userId,
    required String conversationId,
  }) async {
    if (_isRestoringPendingMessages) return;

    _isRestoringPendingMessages = true;

    try {
      final storedMessages =
      await pendingMessageStorage.load(userId);

      // Do not apply results if the user switched conversations
      // while local storage was loading.
      if (_activeUserId != userId ||
          _activeConversationId != conversationId) {
        return;
      }

      final restoredMessages = <PendingMessage>[];

      for (final item in storedMessages) {
        try {
          final pending = PendingMessage.fromMap(item);

          if (pending.conversationId == conversationId &&
              pending.senderId == userId) {
            restoredMessages.add(pending);
          }
        } catch (_) {
          // Ignore malformed local entries.
        }
      }

      // Keep any messages already added while restoration was running.
      final existingIds =
      pendingMessages.map((message) => message.id).toSet();

      for (final pending in restoredMessages) {
        if (!existingIds.contains(pending.id)) {
          pendingMessages.add(pending);
        }
      }

      _sortPendingMessages();
    } catch (_) {
      errorMessage.value = 'Unable to restore pending messages.';
    } finally {
      _isRestoringPendingMessages = false;
    }
  }

  void _sortPendingMessages() {
    pendingMessages.sort(
          (a, b) => a.createdAt.compareTo(b.createdAt),
    );
  }

  Future<void> _persistPendingMessage(
      PendingMessage message,
      ) async {
    await pendingMessageStorage.upsert(
      message.senderId,
      message.toMap(),
    );
  }

  Future<void> _removePersistedMessage(
      PendingMessage message,
      ) async {
    await pendingMessageStorage.remove(
      message.senderId,
      message.id,
    );
  }

  void watchConversation({
    required String conversationId,
    required String userId,
  }) {
    _messagesSubscription?.cancel();

    _activeUserId = userId;
    _activeConversationId = conversationId;

    messages.clear();
    pendingMessages.clear();

    isLoading.value = true;
    errorMessage.value = null;
    _isUpdatingReceipts = false;

    _restorePendingMessages(
      userId: userId,
      conversationId: conversationId,
    );

    _messagesSubscription =
        watchMessagesUseCase(conversationId).listen(
              (newMessages) async {
            messages.assignAll(newMessages);

            final confirmedIds =
            newMessages.map((message) => message.id).toSet();

            final confirmedPending = pendingMessages
                .where((pending) => confirmedIds.contains(pending.id))
                .toList();

            pendingMessages.removeWhere(
                  (pending) => confirmedIds.contains(pending.id),
            );

            for (final pending in confirmedPending) {
              try {
                await _removePersistedMessage(pending);
              } catch (_) {
                // Firestore has confirmed the message.
                // A later restoration can safely reconcile it again.
              }
            }

            isLoading.value = false;

            _updateIncomingReceipts(
              conversationId: conversationId,
              userId: userId,
            );
          },
          onError: (error) {
            errorMessage.value = 'Unable to load messages.';
            isLoading.value = false;
          },
        );
  }

  Future<void> _updateIncomingReceipts({
    required String conversationId,
    required String userId,
  }) async {
    if (_isUpdatingReceipts) return;

    _isUpdatingReceipts = true;

    try {
      await markMessagesAsDeliveredUseCase(
        conversationId: conversationId,
        userId: userId,
      );

      await markMessageReceiptsAsReadUseCase(
        conversationId: conversationId,
        userId: userId,
      );

      await markMessagesAsReadUseCase(
        conversationId: conversationId,
        userId: userId,
      );
    } catch (_) {
      // Receipt updates should not interrupt message loading.
    } finally {
      _isUpdatingReceipts = false;
    }
  }

  Future<bool> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    final messageText = text.trim();

    if (messageText.isEmpty || isSending.value) {
      return false;
    }

    final messageId = Get.find<FirestoreService>()
        .database
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc()
        .id;

    final pendingMessage = PendingMessage(
      id: messageId,
      conversationId: conversationId,
      senderId: senderId,
      text: messageText,
      createdAt: DateTime.now(),
      status: PendingMessageStatus.sending,
    );

    pendingMessages.add(pendingMessage);
    _sortPendingMessages();

    // Save locally before attempting the network request.
    try {
      await _persistPendingMessage(pendingMessage);
    } catch (_) {
      pendingMessages.removeWhere(
            (message) => message.id == messageId,
      );

      errorMessage.value = 'Unable to save message locally.';
      return false;
    }

    return _attemptSend(pendingMessage);
  }

  Future<bool> retryMessage(String messageId) async {
    if (isSending.value) return false;

    final index = pendingMessages.indexWhere(
          (message) => message.id == messageId,
    );

    if (index == -1) return false;

    final pendingMessage = pendingMessages[index].copyWith(
      status: PendingMessageStatus.sending,
    );

    pendingMessages[index] = pendingMessage;

    try {
      await _persistPendingMessage(pendingMessage);
    } catch (_) {
      pendingMessages[index] = pendingMessage.copyWith(
        status: PendingMessageStatus.failed,
      );

      return false;
    }

    return _attemptSend(pendingMessage);
  }

  Future<bool> _attemptSend(
      PendingMessage pendingMessage,
      ) async {
    try {
      isSending.value = true;
      errorMessage.value = null;

      await sendMessageUseCase(
        messageId: pendingMessage.id,
        conversationId: pendingMessage.conversationId,
        senderId: pendingMessage.senderId,
        text: pendingMessage.text,
      );

      // Keep the local copy until Firestore confirms it.
      return true;
    } catch (_) {
      errorMessage.value = 'Unable to send message.';

      final index = pendingMessages.indexWhere(
            (message) => message.id == pendingMessage.id,
      );

      if (index != -1) {
        final failedMessage = pendingMessage.copyWith(
          status: PendingMessageStatus.failed,
        );

        pendingMessages[index] = failedMessage;

        try {
          await _persistPendingMessage(failedMessage);
        } catch (_) {
          // Keep the in-memory failed state even if storage fails.
        }
      }

      return false;
    } finally {
      isSending.value = false;
    }
  }

  @override
  void onClose() {
    _messagesSubscription?.cancel();
    super.onClose();
  }
}
