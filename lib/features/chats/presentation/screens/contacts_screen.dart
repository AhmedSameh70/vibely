
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/conversation.dart';
import '../controllers/conversation_controller.dart';
import '../../../user_search/domain/entities/public_user.dart';
import '../../../messages/presentation/screens/chat_screen.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  void _openConversation(
      Conversation conversation,
      PublicUser user,
      ) {
    Get.to(
          () => ChatScreen(
        conversationId: conversation.id,
        otherUser: user,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.people_outline_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No Contacts Yet',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'People you chat with will appear here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactTile(
      BuildContext context,
      Conversation conversation,
      PublicUser user,
      ) {
    final theme = Theme.of(context);

    final displayName = user.displayName?.trim();
    final username = user.username;
    final photoUrl = user.photoUrl?.trim() ?? '';

    final title = displayName != null && displayName.isNotEmpty
        ? displayName
        : username.isNotEmpty
        ? '@$username'
        : 'Unknown User';

    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -1),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 3,
      ),
      leading: CircleAvatar(
        radius: 23,
        backgroundColor: theme.colorScheme.primaryContainer,
        backgroundImage:
        photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
        child: photoUrl.isEmpty
            ? Icon(
          Icons.person_rounded,
          color: theme.colorScheme.primary,
          size: 22,
        )
            : null,
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: username.isNotEmpty
          ? Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          '@$username',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      )
          : null,
      trailing: Icon(
        Icons.chat_bubble_outline_rounded,
        size: 20,
        color: theme.colorScheme.primary,
      ),
      onTap: () => _openConversation(conversation, user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ConversationController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Contacts',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        final conversations = controller.conversations;
        final isLoading = controller.isWatchingConversations.value;
        final error = controller.errorMessage.value;

        if (isLoading && conversations.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (error != null && conversations.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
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
                ],
              ),
            ),
          );
        }

        if (conversations.isEmpty) {
          return _buildEmptyState(context);
        }

        final contacts = conversations
            .map((conversation) {
          final user = controller.otherUsers[conversation.id];

          if (user == null) return null;

          return MapEntry(conversation, user);
        })
            .whereType<MapEntry<Conversation, PublicUser>>()
            .toList();

        if (contacts.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: contacts.length,
          separatorBuilder: (_, _) => Divider(
            height: 1,
            indent: 70,
            endIndent: 18,
            color: theme.dividerColor.withValues(alpha: 0.4),
          ),
          itemBuilder: (context, index) {
            final entry = contacts[index];

            return _buildContactTile(
              context,
              entry.key,
              entry.value,
            );
          },
        );
      }),
    );
  }
}
