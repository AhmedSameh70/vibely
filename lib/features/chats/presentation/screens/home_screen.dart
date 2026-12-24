
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../authentication/presentation/controllers/auth_controller.dart';
import '../../../chats/domain/entities/conversation.dart';
import '../../../chats/presentation/controllers/conversation_controller.dart';
import '../../../messages/presentation/screens/chat_screen.dart';
import '../../../user_search/domain/entities/public_user.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ConversationController _conversationController;

  bool _showUnreadOnly = false;

  @override
  void initState() {
    super.initState();

    _conversationController = Get.find<ConversationController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final currentUserId =
          Get.find<AuthController>().currentUser.value?.uid;

      if (currentUserId != null && currentUserId.isNotEmpty) {
        _conversationController.watchConversations(currentUserId);
      }
    });
  }

  void _openUserSearch() {
    Get.toNamed(AppRoutes.userSearch);
  }

  void _openConversation(
      Conversation conversation,
      PublicUser otherUser,
      ) {
    Get.to(
          () => ChatScreen(
        conversationId: conversation.id,
        otherUser: otherUser,
      ),
    );
  }

  String _formatMessageTime(DateTime? dateTime) {
    if (dateTime == null) return '';

    final now = DateTime.now();

    final isToday = now.year == dateTime.year &&
        now.month == dateTime.month &&
        now.day == dateTime.day;

    final yesterday = now.subtract(const Duration(days: 1));

    final isYesterday = yesterday.year == dateTime.year &&
        yesterday.month == dateTime.month &&
        yesterday.day == dateTime.day;

    if (isToday) {
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    }

    if (isYesterday) return 'Yesterday';

    if (now.year == dateTime.year) {
      return '${dateTime.day}/${dateTime.month}';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Text(
          'Vibely',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 29,
            letterSpacing: -1.2,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: theme.colorScheme.surfaceContainerHighest
              .withValues(alpha: 0.48),
          child: InkWell(
            onTap: _openUserSearch,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Search by username...',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
      BuildContext context, {
        required String label,
        required bool selected,
        int? count,
        required VoidCallback onTap,
      }) {
    final theme = Theme.of(context);

    return Material(
      color: selected
          ? theme.colorScheme.primary
          : theme.colorScheme.surfaceContainerHighest
          .withValues(alpha: 0.42),
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected
                      ? Colors.white
                      : theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (count != null && count > 0) ...[
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(
      BuildContext context,
      int unreadConversations,
      ) {
    return Row(
      children: [
        _buildFilterChip(
          context,
          label: 'All',
          selected: !_showUnreadOnly,
          onTap: () {
            setState(() => _showUnreadOnly = false);
          },
        ),
        const SizedBox(width: 10),
        _buildFilterChip(
          context,
          label: 'Unread',
          count: unreadConversations,
          selected: _showUnreadOnly,
          onTap: () {
            setState(() => _showUnreadOnly = true);
          },
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
      BuildContext context,
      int chatCount,
      ) {
    final theme = Theme.of(context);

    return Text(
      '$chatCount ${chatCount == 1 ? 'chat' : 'chats'}',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildAvatar(
      BuildContext context,
      PublicUser? user,
      ) {
    final theme = Theme.of(context);
    final photoUrl = user?.photoUrl?.trim() ?? '';

    return CircleAvatar(
      radius: 25,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
      child: photoUrl.isNotEmpty
          ? ClipOval(
        child: Image.network(
          photoUrl,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.person_rounded,
              color: theme.colorScheme.primary,
              size: 29,
            );
          },
        ),
      )
          : Icon(
        Icons.person_rounded,
        color: theme.colorScheme.primary,
        size: 29,
      ),
    );
  }

  Widget _buildUnreadBadge(
      BuildContext context,
      int unreadCount,
      ) {
    final theme = Theme.of(context);

    if (unreadCount <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      constraints: const BoxConstraints(
        minWidth: 22,
        minHeight: 22,
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        unreadCount > 99 ? '99+' : '$unreadCount',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }

  Widget _buildConversationTile(
      BuildContext context,
      Conversation conversation,
      ) {
    final theme = Theme.of(context);

    return Obx(() {
      final otherUser =
      _conversationController.otherUsers[conversation.id];

      final currentUserId =
          Get.find<AuthController>().currentUser.value?.uid;

      final unreadCount = currentUserId == null
          ? 0
          : (conversation.unreadCounts[currentUserId] ?? 0);

      final displayName = otherUser?.displayName?.trim();
      final username = otherUser?.username ?? '';

      final title = displayName != null && displayName.isNotEmpty
          ? displayName
          : username.isNotEmpty
          ? '@$username'
          : 'Loading profile...';

      final rawMessage = conversation.lastMessage?.trim() ?? '';
      final lastMessage = rawMessage.isNotEmpty
          ? rawMessage
          : 'Start a conversation';

      final isMyMessage =
          conversation.lastMessageSenderId == currentUserId &&
              rawMessage.isNotEmpty;

      final messagePreview =
      isMyMessage ? 'You: $lastMessage' : lastMessage;

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: otherUser == null
              ? null
              : () => _openConversation(conversation, otherUser),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 12,
            ),
            child: Row(
              children: [
                _buildAvatar(context, otherUser),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        messagePreview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatMessageTime(conversation.lastMessageAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildUnreadBadge(context, unreadCount),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.forum_outlined,
                size: 38,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Your conversations start here',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              'Find people and start a conversation.\n'
                  'Your messages will appear here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.6,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _openUserSearch,
              icon: const Icon(Icons.person_search_rounded),
              label: const Text('Find people'),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.primary,
                side: BorderSide(
                  color: theme.colorScheme.primary.withValues(alpha: 0.4),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnreadEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.mark_chat_read_outlined,
            size: 42,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 14),
          Text(
            "You're all caught up",
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'No unread conversations right now.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              setState(() => _showUnreadOnly = false);
            },
            child: const Text('View all messages'),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationList(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final conversations = _conversationController.conversations;

      final isLoading =
          _conversationController.isWatchingConversations.value;

      final error = _conversationController.errorMessage.value;

      final currentUserId =
          Get.find<AuthController>().currentUser.value?.uid;

      final visibleConversations = _showUnreadOnly
          ? conversations.where((conversation) {
        if (currentUserId == null) return false;

        return (conversation.unreadCounts[currentUserId] ?? 0) > 0;
      }).toList()
          : conversations.toList();

      if (isLoading && conversations.isEmpty) {
        return Center(
          child: CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
        );
      }

      if (error != null && conversations.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 42,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                error,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  final userId =
                      Get.find<AuthController>().currentUser.value?.uid;

                  if (userId != null) {
                    _conversationController.watchConversations(userId);
                  }
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        );
      }

      if (conversations.isEmpty) {
        return _buildEmptyState(context);
      }

      if (visibleConversations.isEmpty) {
        return _buildUnreadEmptyState(context);
      }

      return ListView.separated(
        padding: const EdgeInsets.only(bottom: 20),
        itemCount: visibleConversations.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          indent: 72,
          color: theme.dividerColor.withValues(alpha: 0.55),
        ),
        itemBuilder: (context, index) {
          return _buildConversationTile(
            context,
            visibleConversations[index],
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildSearchBar(context),
              const SizedBox(height: 28),

              // Filters and chat count are now aligned in one row.
              Obx(() {
                final conversations = _conversationController.conversations;

                final chatCount = conversations.length;

                final currentUserId =
                    Get.find<AuthController>().currentUser.value?.uid;

                final unreadCount = currentUserId == null
                    ? 0
                    : conversations.where((conversation) {
                  return (conversation.unreadCounts[currentUserId] ??
                      0) >
                      0;
                }).length;

                return Row(
                  children: [
                    _buildFilters(context, unreadCount),
                    const Spacer(),
                    _buildSectionHeader(context, chatCount),
                  ],
                );
              }),

              const SizedBox(height: 12),

              Expanded(
                child: _buildConversationList(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
