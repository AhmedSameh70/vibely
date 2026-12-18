
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';

import '../../../authentication/presentation/controllers/auth_controller.dart';
import '../../../user_search/domain/entities/public_user.dart';

import '../../domain/entities/message.dart';

import '../bindings/message_binding.dart';
import '../controllers/message_controller.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final PublicUser otherUser;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.otherUser,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

  bool _isNewMessageSnackBarVisible = false;

  late final MessageController messageController;

  final TextEditingController textController =
  TextEditingController();

  final ScrollController _scrollController =
  ScrollController();

  bool _isNearBottom = true;
  bool _hasReceivedInitialSnapshot = false;

  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();

    // Register messaging dependencies for this screen.
    MessageBinding().dependencies();

    messageController = Get.find<MessageController>();

    // Get the currently authenticated user.
    final currentUserId =
        Get.find<AuthController>().currentUser.value?.uid;

    if (currentUserId == null || currentUserId.isEmpty) {
      Get.snackbar(
        'Authentication Required',
        'Please sign in again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

// Start listening to messages and mark them as read.
    messageController.watchConversation(
      conversationId: widget.conversationId,
      userId: currentUserId,
    );

    // Monitor the user's scroll position.
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    // Release controllers and subscriptions.
    textController.dispose();

    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();

    Get.delete<MessageController>();

    super.dispose();
  }

  // Checks whether the user is close to the latest message.

  // Tracks the user's scroll position and dismisses the notification.
  // Tracks whether the user is viewing the latest messages.
  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    // With a reversed list, offset zero is the bottom.
    _isNearBottom = _scrollController.offset <= 120;

    // Dismiss the notification when the user returns to the latest messages.
    if (_isNearBottom && _isNewMessageSnackBarVisible) {
      _isNewMessageSnackBarVisible = false;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }


  // Scrolls smoothly to the latest message.

  // Scrolls to the actual latest message after the list is updated.
  // Scrolls directly to the latest message.
  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;

    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }


  // Displays a notification when a new message arrives.

  // Displays a clear and readable new-message notification.

  // Displays a compact, tappable new-message notification.
  void _showNewMessageNotification() {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    _isNewMessageSnackBarVisible = true;

    final snackBarController = messenger.showSnackBar(
      SnackBar(
        content: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            // Scroll to the latest message when tapped.
            _scrollToBottom();
          },
          child: const Row(
            children: [
              Icon(
                Icons.mark_chat_unread_rounded,
                color: Colors.white,
                size: 19,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'New message received',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ],
          ),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        backgroundColor: const Color(0xFF172A40),
        elevation: 8,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
      ),
    );

    // Reset the visibility flag when the notification disappears.
    snackBarController.closed.then((_) {
      _isNewMessageSnackBarVisible = false;
    });
  }



  // Handles new messages without interrupting the user's reading.
  void _handleMessageUpdates(List<Message> currentMessages) {
    final currentCount = currentMessages.length;

    // Ignore the initial message snapshot.
    if (!_hasReceivedInitialSnapshot) {
      _hasReceivedInitialSnapshot = true;
      _lastMessageCount = currentCount;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollToBottom();
        }
      });

      return;
    }

    // Ignore updates that do not add new messages.
    if (currentCount <= _lastMessageCount) return;

    _lastMessageCount = currentCount;

    final latestMessage = currentMessages.last;

    final currentUserId =
        Get.find<AuthController>().currentUser.value?.uid;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (_isNearBottom) {
        // Keep the latest message visible.
        _scrollToBottom();
      } else if (latestMessage.senderId != currentUserId) {
        // Notify the user without interrupting scrolling.
        _showNewMessageNotification();
      }
    });
  }

  // Builds a styled message bubble.
  Widget _buildMessageBubble(
      BuildContext context,
      Message message,
      bool isMe,
      ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bubbleColor = isMe
        ? AppColors.primary
        : isDark
        ? AppColors.darkCard
        : AppColors.lightSurface;

    final textColor = isMe
        ? AppColors.darkBackground
        : isDark
        ? AppColors.darkText
        : AppColors.lightText;

    final time = message.createdAt.toLocal();

    final formattedTime =
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment:
      isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: textColor,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              formattedTime,
              style: theme.textTheme.labelSmall?.copyWith(
                color: textColor.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Sends a message using the authenticated user.
  Future<void> _sendMessage() async {
    final text = textController.text.trim();

    if (text.isEmpty || messageController.isSending.value) {
      return;
    }

    final authController = Get.find<AuthController>();



    final currentUser = authController.currentUser.value;

    if (currentUser == null) {
      Get.snackbar(
        'Authentication Required',
        'Please sign in again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final success = await messageController.sendMessage(
      conversationId: widget.conversationId,
      senderId: currentUser.uid,
      text: text,
    );

    if (!mounted) return;

    if (success) {
      textController.clear();
    } else {
      Get.snackbar(
        'Message Failed',
        messageController.errorMessage.value ??
            'Unable to send message.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor:
              AppColors.primary.withValues(alpha: 0.15),
              backgroundImage:
              widget.otherUser.photoUrl != null &&
                  widget.otherUser.photoUrl!.isNotEmpty
                  ? NetworkImage(widget.otherUser.photoUrl!)
                  : null,
              child: widget.otherUser.photoUrl == null ||
                  widget.otherUser.photoUrl!.isEmpty
                  ? const Icon(
                Icons.person_rounded,
                color: AppColors.primary,
              )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.otherUser.displayName ??
                        widget.otherUser.username,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '@${widget.otherUser.username}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.darkSecondaryText
                          : AppColors.lightSecondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // Real-time messages list.
            Expanded(
              child: Obx(() {
                if (messageController.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (messageController.errorMessage.value != null) {
                  return Center(
                    child: Text(
                      messageController.errorMessage.value!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  );
                }

                final messages =
                messageController.messages.toList();

                // Detect newly received messages.
                _handleMessageUpdates(messages);

                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      'No messages yet. Say hello!',
                      style: theme.textTheme.bodyLarge,
                    ),
                  );
                }

                final currentUserId =
                    Get.find<AuthController>()
                        .currentUser.value?.uid;

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    // Display newest messages first in the reversed list.
                    final message = messages[messages.length - 1 - index];

                    final isMe = message.senderId == currentUserId;

                    return _buildMessageBubble(
                      context,
                      message,
                      isMe,
                    );
                  },
                );
              }),
            ),

            // Message input area.
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkCard
                    : AppColors.lightCard,
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization:
                      TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Send message button.
                  Obx(() {
                    return IconButton.filled(
                      onPressed:
                      messageController.isSending.value
                          ? null
                          : _sendMessage,
                      icon: messageController.isSending.value
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(Icons.send_rounded),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
