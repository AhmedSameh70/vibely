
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

  @override
  void initState() {
    super.initState();

    _conversationController = Get.find<ConversationController>();

    final currentUserId =
        Get.find<AuthController>().currentUser.value?.uid;

    if (currentUserId != null && currentUserId.isNotEmpty) {
      _conversationController.watchConversations(currentUserId);
    }
  }

  Future<void> _logout() async {
    final authController = Get.find<AuthController>();

    if (authController.isLoading.value) return;

    final success = await authController.signOut();

    if (success) {
      Get.offAllNamed(AppRoutes.login);
    } else {
      Get.snackbar(
        'Logout Failed',
        authController.errorMessage.value ?? 'Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
    }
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
    final difference = now.difference(dateTime);

    if (difference.inDays == 0 && now.day == dateTime.day) {
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    }

    if (difference.inDays == 1 ||
        (now.year == dateTime.year &&
            now.month == dateTime.month &&
            now.day - dateTime.day == 1)) {
      return 'Yesterday';
    }

    if (now.year == dateTime.year) {
      return '${dateTime.day}/${dateTime.month}';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  Widget _buildSearchBar(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerHighest
          .withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: _openUserSearch,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                color: theme.colorScheme.onSurfaceVariant,
                size: 23,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Search by username...',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(35),
            ),
            child: Icon(
              Icons.forum_rounded,
              size: 55,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No conversations yet',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your conversations will appear here.\n'
                'Start connecting with people!',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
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

      final lastMessage = conversation.lastMessage?.trim();

      return ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 8,
        ),
        leading: CircleAvatar(
          radius: 27,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
          child: otherUser?.photoUrl != null &&
              otherUser!.photoUrl!.isNotEmpty
              ? ClipOval(
            child: Image.network(
              otherUser.photoUrl!,
              width: 54,
              height: 54,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.person_rounded,
                  color: theme.colorScheme.primary,
                  size: 30,
                );
              },
            ),
          )
              : Icon(
            Icons.person_rounded,
            color: theme.colorScheme.primary,
            size: 30,
          ),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            lastMessage != null && lastMessage.isNotEmpty
                ? lastMessage
                : 'Start a conversation',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (unreadCount > 0) ...[
              Container(
                constraints: const BoxConstraints(
                  minWidth: 22,
                  minHeight: 22,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 3,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Text(
              _formatMessageTime(conversation.lastMessageAt),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),

        onTap: otherUser == null
            ? null
            : () => _openConversation(conversation, otherUser),
      );
    });
  }

  Widget _buildConversationList(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final conversations = _conversationController.conversations;
      final isLoading = _conversationController.isWatchingConversations;
      final error = _conversationController.errorMessage.value;

      if (isLoading.value && conversations.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      if (error != null && conversations.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 45,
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

      return ListView.separated(
        itemCount: conversations.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: theme.dividerColor.withValues(alpha: 0.5),
        ),
        itemBuilder: (context, index) {
          return _buildConversationTile(
            context,
            conversations[index],
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vibely',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBar(context),

              const SizedBox(height: 28),

              Text(
                'Messages',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: _buildConversationList(context),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.snackbar(
            'New Conversation',
            'Contact selection will be added soon.',
          );
        },
        child: const Icon(Icons.chat_rounded),
      ),
    );
  }
}
