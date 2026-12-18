
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../messages/presentation/screens/chat_screen.dart';
import '../../../../core/theme/app_colors.dart';

import '../../../authentication/presentation/controllers/auth_controller.dart';
import '../../../chats/presentation/controllers/conversation_controller.dart';

import '../../domain/entities/public_user.dart';

class PublicProfileScreen extends StatelessWidget {
  final PublicUser user;

  const PublicProfileScreen({
    super.key,
    required this.user,
  });

  // Builds the user's profile image with a fallback avatar.
  Widget _buildProfileAvatar() {
    final photoUrl = user.photoUrl?.trim();

    if (photoUrl == null || photoUrl.isEmpty) {
      return _buildDefaultAvatar();
    }

    return CircleAvatar(
      radius: 58,
      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
      backgroundImage: NetworkImage(photoUrl),
      onBackgroundImageError: (_, _) {},
    );
  }

  // Displays a default avatar when no profile image is available.
  Widget _buildDefaultAvatar() {
    return const CircleAvatar(
      radius: 58,
      backgroundColor: AppColors.primary,
      child: Icon(
        Icons.person_rounded,
        size: 65,
        color: AppColors.darkBackground,
      ),
    );
  }

  // Starts a conversation with the profile owner.
  Future<void> _startConversation() async {
    final authController = Get.find<AuthController>();
    final conversationController = Get.find<ConversationController>();

    final currentUser = authController.currentUser.value;

    if (currentUser == null) {
      Get.snackbar(
        'Authentication Required',
        'Please sign in again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (currentUser.uid == user.uid) {
      Get.snackbar(
        'Your Profile',
        'You cannot start a conversation with yourself.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final conversation = await conversationController.startConversation(
      currentUserId: currentUser.uid,
      otherUserId: user.uid,
    );

    if (conversation == null) {
      Get.snackbar(
        'Conversation Failed',
        conversationController.errorMessage.value ??
            'Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Navigate to the conversation screen.
    Get.to(
          () => ChatScreen(
        conversationId: conversation.id,
        otherUser: user,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 40),

                _buildProfileAvatar(),

                const SizedBox(height: 20),

                Text(
                  user.displayName ?? user.username,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                Text(
                  '@${user.username}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkSecondaryText
                        : AppColors.lightSecondaryText,
                  ),
                ),

                const SizedBox(height: 32),

                // Displays public profile information.
                Card(
                  color: isDark
                      ? AppColors.darkCard
                      : AppColors.lightCard,
                  child: ListTile(
                    leading: const Icon(
                      Icons.alternate_email_rounded,
                      color: AppColors.primary,
                    ),
                    title: const Text('Username'),
                    subtitle: Text('@${user.username}'),
                  ),
                ),

                const Spacer(),

                // Starts or retrieves an existing conversation.
                Obx(() {
                  final controller =
                  Get.find<ConversationController>();

                  final isLoading = controller.isLoading.value;

                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isLoading
                          ? null
                          : _startConversation,
                      icon: isLoading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(
                        Icons.chat_bubble_outline_rounded,
                      ),
                      label: Text(
                        isLoading ? 'Please wait...' : 'Message',
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
