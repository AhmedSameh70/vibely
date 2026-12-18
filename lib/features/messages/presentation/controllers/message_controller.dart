
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../domain/entities/message.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/watch_messages_usecase.dart';
import '../../domain/usecases/mark_messages_as_read_usecase.dart';

class MessageController extends GetxController {
  final SendMessageUseCase sendMessageUseCase;
  final WatchMessagesUseCase watchMessagesUseCase;
  final MarkMessagesAsReadUseCase markMessagesAsReadUseCase;

  MessageController({
    required this.sendMessageUseCase,
    required this.watchMessagesUseCase,
    required this.markMessagesAsReadUseCase,
  });

  final RxList<Message> messages = <Message>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;

  final RxnString errorMessage = RxnString();

  StreamSubscription<List<Message>>? _messagesSubscription;

  // Starts listening to messages and marks them as read.
  void watchConversation({
    required String conversationId,
    required String userId,
  }) {
    _messagesSubscription?.cancel();

    isLoading.value = true;
    errorMessage.value = null;

    _messagesSubscription = watchMessagesUseCase(conversationId).listen(
          (newMessages) {
        messages.assignAll(newMessages);
        isLoading.value = false;

        // Reset unread count whenever the message stream updates.
        markMessagesAsReadUseCase(
          conversationId: conversationId,
          userId: userId,
        ).catchError((error) {
          // Keep message loading independent from read-status updates.
        });
      },
      onError: (error) {
        errorMessage.value = 'Unable to load messages.';
        isLoading.value = false;
      },
    );
  }

  // Sends a new text message.
  Future<bool> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    final messageText = text.trim();

    if (messageText.isEmpty || isSending.value) {
      return false;
    }

    try {
      isSending.value = true;
      errorMessage.value = null;

      await sendMessageUseCase(
        conversationId: conversationId,
        senderId: senderId,
        text: messageText,
      );

      return true;
    } catch (error, stackTrace) {
      debugPrint('========== SEND MESSAGE ERROR ==========');
      debugPrint('Error: $error');
      debugPrint('Stack trace: $stackTrace');
      debugPrint('========================================');

      errorMessage.value = 'Unable to send message.';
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
