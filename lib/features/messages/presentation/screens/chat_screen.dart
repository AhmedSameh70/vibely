
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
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
  bool _isNearBottom = true;
  bool _hasReceivedInitialSnapshot = false;

  final Set<String> _knownMessageIds = {};
  final Set<String> _pendingAnimationIds = {};

  late final MessageController messageController;

  final TextEditingController textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    MessageBinding().dependencies();
    messageController = Get.find<MessageController>();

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

    messageController.watchConversation(
      conversationId: widget.conversationId,
      userId: currentUserId,
    );

    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    textController.dispose();

    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();

    Get.delete<MessageController>();

    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    _isNearBottom = _scrollController.offset <= 120;

    if (_isNearBottom && _isNewMessageSnackBarVisible) {
      _isNewMessageSnackBarVisible = false;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;

    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  void _showNewMessageNotification() {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    _isNewMessageSnackBarVisible = true;

    final snackBarController = messenger.showSnackBar(
      SnackBar(
        content: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _scrollToBottom,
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
                color: AppColors.secondary,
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
          ),
        ),
      ),
    );

    snackBarController.closed.then((_) {
      _isNewMessageSnackBarVisible = false;
    });
  }

  // Tracks newly received Firestore messages.
  void _handleMessageUpdates(List<Message> currentMessages) {
    if (!_hasReceivedInitialSnapshot) {
      _hasReceivedInitialSnapshot = true;

      _knownMessageIds.addAll(
        currentMessages.map((message) => message.id),
      );

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToBottom();
      });

      return;
    }

    final newMessages = currentMessages
        .where(
          (message) => !_knownMessageIds.contains(message.id),
    )
        .toList();

    if (newMessages.isEmpty) return;

    for (final message in newMessages) {
      _knownMessageIds.add(message.id);
      _pendingAnimationIds.add(message.id);
    }

    final latestMessage = currentMessages.last;

    final currentUserId =
        Get.find<AuthController>().currentUser.value?.uid;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (_isNearBottom) {
        _scrollToBottom();
      } else if (latestMessage.senderId != currentUserId) {
        _showNewMessageNotification();
      }
    });
  }

  String _formatTime(DateTime dateTime) {
    final time = dateTime.toLocal();

    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  // Displays a normal Firestore message.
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
        ? Colors.white
        : isDark
        ? AppColors.darkText
        : AppColors.lightText;

    final timeColor = isMe
        ? Colors.white.withValues(alpha: 0.75)
        : isDark
        ? AppColors.darkSecondaryText
        : AppColors.lightSecondaryText;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.fromLTRB(12, 6, 11, 5),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(19),
            topRight: const Radius.circular(19),
            bottomLeft: Radius.circular(isMe ? 19 : 5),
            bottomRight: Radius.circular(isMe ? 5 : 19),
          ),
          border: isMe
              ? null
              : Border.all(
            color: isDark
                ? AppColors.borderDark
                : AppColors.borderLight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isDark ? 0.08 : 0.035,
              ),
              blurRadius: 8,
              offset: const Offset(0, 3),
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
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.createdAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: timeColor,
                    fontSize: 10,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 5),
                  Icon(
                    message.deliveredAt == null
                        ? Icons.check_rounded
                        : Icons.done_all_rounded,
                    size: 15,
                    color: message.readAt != null
                        ? const Color(0xFF35A9E8)
                        : Colors.white.withValues(alpha: 0.75),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Displays a locally stored message that has not yet
  // been confirmed by the Firestore message stream.
  Widget _buildPendingMessageBubble(
      BuildContext context,
      PendingMessage message,
      ) {
    final theme = Theme.of(context);
    final isFailed = message.status == PendingMessageStatus.failed;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.fromLTRB(13, 8, 11, 7),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.75),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(19),
            topRight: Radius.circular(19),
            bottomLeft: Radius.circular(19),
            bottomRight: Radius.circular(5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.createdAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 8),
                if (isFailed) ...[
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Failed',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(() {
                    final isSending = messageController.isSending.value;

                    return InkWell(
                      onTap: isSending
                          ? null
                          : () => _retryMessage(message.id),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 3,
                        ),
                        child: Text(
                          'Retry',
                          style: TextStyle(
                            color: isSending
                                ? Colors.white54
                                : Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    );
                  }),
                ] else
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Animates newly received messages.
  Widget _buildAnimatedMessage(
      BuildContext context,
      Message message,
      bool isMe,
      ) {
    final shouldAnimate = _pendingAnimationIds.contains(message.id);

    return TweenAnimationBuilder<double>(
      key: ValueKey(message.id),
      tween: Tween<double>(
        begin: shouldAnimate ? 0 : 1,
        end: 1,
      ),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      onEnd: () {
        _pendingAnimationIds.remove(message.id);
      },
      builder: (context, value, child) {
        final horizontalOffset = isMe ? 22.0 : -22.0;

        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              horizontalOffset * (1 - value),
              12 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: _buildMessageBubble(
        context,
        message,
        isMe,
      ),
    );
  }

  // Sends a new message.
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

    // The message remains visible in the chat if sending fails.
    textController.clear();

    if (!success) {
      Get.snackbar(
        'Message Failed',
        'Your message is saved here. Tap Retry to send it again.',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Retries a failed message using its original message ID.
  Future<void> _retryMessage(String messageId) async {
    final success = await messageController.retryMessage(messageId);

    if (!mounted || success) return;

    Get.snackbar(
      'Message Failed',
      messageController.errorMessage.value ??
          'Unable to send message.',
      snackPosition: SnackPosition.TOP,
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final name = widget.otherUser.displayName?.trim().isNotEmpty == true
        ? widget.otherUser.displayName!
        : widget.otherUser.username;

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 5, 14, 9),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.94)
            : AppColors.lightSurface.withValues(alpha: 0.94),
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? AppColors.borderDark
                : AppColors.borderLight,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: Get.back,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: theme.colorScheme.onSurface,
            ),
          ),
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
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
              size: 21,
            )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@${widget.otherUser.username}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.darkSecondaryText
                        : AppColors.lightSecondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                Get.to(
                      () => ProfileScreen(
                        userId: widget.otherUser.uid,
                      ),
                );
              },
              icon: const Icon(
                Icons.more_horiz_rounded,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final name = widget.otherUser.displayName?.trim().isNotEmpty == true
        ? widget.otherUser.displayName!
        : widget.otherUser.username;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 34,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Start a conversation',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Say hello to $name and start chatting.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.darkSecondaryText
                    : AppColors.lightSecondaryText,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.97)
            : AppColors.lightSurface.withValues(alpha: 0.97),
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppColors.borderDark
                : AppColors.borderLight,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isDark ? 0.08 : 0.025,
            ),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkCard
                    : AppColors.lightBackground,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isDark
                      ? AppColors.borderDark
                      : AppColors.borderLight,
                ),
              ),
              child: TextField(
                controller: textController,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: 'Write a message...',
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkSecondaryText
                        : AppColors.lightSecondaryText,
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Obx(() {
            final isSending = messageController.isSending.value;

            return SizedBox(
              width: 44,
              height: 44,
              child: IconButton.filled(
                onPressed: isSending ? null : _sendMessage,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                  AppColors.primary.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  },
                  child: isSending
                      ? const SizedBox(
                    key: ValueKey('sending'),
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(
                    Icons.send_rounded,
                    key: ValueKey('send'),
                    size: 20,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.lightBackground,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Stack(
                children: [
                  Positioned(
                    top: 35,
                    right: -65,
                    child: IgnorePointer(
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(
                            alpha: isDark ? 0.035 : 0.025,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Obx(() {
                    if (messageController.isLoading.value) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }

                    final hasNoMessages =
                        messageController.messages.isEmpty &&
                            messageController.pendingMessages.isEmpty;

                    if (messageController.errorMessage.value != null &&
                        hasNoMessages) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            messageController.errorMessage.value!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      );
                    }

                    final messages =
                    messageController.messages.toList();

                    final pendingMessages =
                    messageController.pendingMessages.toList();

                    _handleMessageUpdates(messages);

                    // Merge confirmed and local pending messages.
                    final displayItems = <Object>[
                      ...messages,
                      ...pendingMessages,
                    ];

                    displayItems.sort((a, b) {
                      final aTime = a is Message
                          ? a.createdAt
                          : (a as PendingMessage).createdAt;

                      final bTime = b is Message
                          ? b.createdAt
                          : (b as PendingMessage).createdAt;

                      return aTime.compareTo(bTime);
                    });

                    if (displayItems.isEmpty) {
                      return _buildEmptyState(context);
                    }

                    final currentUserId =
                        Get.find<AuthController>()
                            .currentUser.value?.uid;

                    return ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(
                        14,
                        12,
                        14,
                        14,
                      ),
                      itemCount: displayItems.length,
                      findChildIndexCallback: (key) {
                        if (key is ValueKey<String>) {
                          final itemIndex =
                          displayItems.indexWhere((item) {
                            if (item is Message) {
                              return item.id == key.value;
                            }

                            if (item is PendingMessage) {
                              return item.id == key.value;
                            }

                            return false;
                          });

                          if (itemIndex != -1) {
                            return displayItems.length - 1 - itemIndex;
                          }
                        }

                        return null;
                      },

                      itemBuilder: (context, index) {
                        final item = displayItems[displayItems.length - 1 - index];

                        final currentSenderId = item is Message
                            ? item.senderId
                            : (item as PendingMessage).senderId;

                        final hasPreviousItem = index < displayItems.length - 1;

                        final previousItem = hasPreviousItem
                            ? displayItems[displayItems.length - 2 - index]
                            : null;

                        final previousSenderId = previousItem == null
                            ? null
                            : previousItem is Message
                            ? previousItem.senderId
                            : (previousItem as PendingMessage).senderId;

                        final senderChanged = previousSenderId != null &&
                            previousSenderId != currentSenderId;

                        final extraSpacing = senderChanged ? 6.0 : 0.0;

                        final bubble = item is PendingMessage
                            ? KeyedSubtree(
                          key: ValueKey(item.id),
                          child: _buildPendingMessageBubble(context, item),
                        )
                            : _buildAnimatedMessage(
                          context,
                          item as Message,
                          currentSenderId == currentUserId,
                        );

                        return Padding(
                          padding: EdgeInsets.only(
                            top: extraSpacing,
                          ),
                          child: bubble,
                        );
                      },

                    );
                  }),
                ],
              ),
            ),
            _buildMessageInput(context),
          ],
        ),
      ),
    );
  }
}
