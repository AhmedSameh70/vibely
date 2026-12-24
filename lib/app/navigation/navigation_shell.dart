
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../features/authentication/presentation/controllers/auth_controller.dart';
import '../../features/chats/presentation/controllers/conversation_controller.dart';
import '../../features/chats/presentation/screens/contacts_screen.dart';
import '../../features/chats/presentation/screens/home_screen.dart';
import '../../features/profile/presentation/controllers/profile_controller.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import 'navigation_controller.dart';

class NavigationShell extends StatelessWidget {
  const NavigationShell({super.key});

  @override
  Widget build(BuildContext context) {
    final navigationController = Get.find<NavigationController>();

    return Obx(() {
      final selectedIndex = navigationController.selectedIndex.value;

      return Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: selectedIndex,
          children: const [
            HomeScreen(),
            ContactsScreen(),
            ProfileScreen(),
            SettingsScreen(),
          ],
        ),
        bottomNavigationBar: _buildFloatingNavigation(
          context,
          navigationController,
          selectedIndex,
        ),
      );
    });
  }

  Widget _buildFloatingNavigation(
      BuildContext context,
      NavigationController controller,
      int selectedIndex,
      ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 9),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 24,
              sigmaY: 24,
            ),
            child: Container(
              height: 62,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(
                  alpha: isDark ? 0.76 : 0.72,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(
                    alpha: isDark ? 0.25 : 0.18,
                  ),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(
                      alpha: isDark ? 0.12 : 0.09,
                    ),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / 4;

                  return Stack(
                    children: [
                      // The only navigation animation.
                      AnimatedAlign(
                        alignment: Alignment(
                          -1 + (selectedIndex * 2 / 3),
                          0,
                        ),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeInOutCubicEmphasized,
                        child: SizedBox(
                          width: itemWidth,
                          height: 56,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 3,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.tertiary.withValues(
                                  alpha: isDark ? 0.24 : 0.75,
                                ),
                                borderRadius: BorderRadius.circular(23),
                                border: Border.all(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.08,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          _buildDestination(
                            context,
                            controller,
                            index: 0,
                            label: 'Chats',
                            icon: Icons.wechat_outlined,
                            selectedIndex: selectedIndex,
                            showUnreadBadge: true,
                          ),
                          _buildDestination(
                            context,
                            controller,
                            index: 1,
                            label: 'Contacts',
                            icon: Icons.groups_rounded,
                            selectedIndex: selectedIndex,
                          ),
                          _buildDestination(
                            context,
                            controller,
                            index: 2,
                            label: 'Profile',
                            icon: Icons.person_rounded,
                            selectedIndex: selectedIndex,
                            isProfile: true,
                          ),
                          _buildDestination(
                            context,
                            controller,
                            index: 3,
                            label: 'Settings',
                            icon: Icons.settings_rounded,
                            selectedIndex: selectedIndex,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDestination(
      BuildContext context,
      NavigationController controller, {
        required int index,
        required String label,
        required IconData icon,
        required int selectedIndex,
        bool showUnreadBadge = false,
        bool isProfile = false,
      }) {
    final theme = Theme.of(context);
    final isSelected = selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => controller.changeTab(index),
        child: SizedBox(
          height: 62,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 27,
                child: Center(
                  child: _buildDestinationIcon(
                    context,
                    icon,
                    isSelected,
                    isProfile,
                    showUnreadBadge,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight:
                  isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDestinationIcon(
      BuildContext context,
      IconData icon,
      bool isSelected,
      bool isProfile,
      bool showUnreadBadge,
      ) {
    final theme = Theme.of(context);

    final color = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;

    final Widget iconWidget;

    if (isProfile) {
      iconWidget = _buildProfileAvatar(context);
    } else {
      iconWidget = Icon(
        icon,
        size: 27,
        color: color,
      );
    }

    if (showUnreadBadge) {
      return _buildChatsIconWithBadge(context, iconWidget);
    }

    return iconWidget;
  }

  Widget _buildProfileAvatar(BuildContext context) {
    return Obx(() {
      final profileController = Get.find<ProfileController>();

      final photoUrl =
          profileController.userProfile.value?.photoUrl?.trim() ?? '';

      if (photoUrl.isEmpty) {
        return CircleAvatar(
          radius: 13,
          backgroundColor:
          Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
          child: Icon(
            Icons.person_rounded,
            size: 19,
            color: Theme.of(context).colorScheme.primary,
          ),
        );
      }

      return CircleAvatar(
        radius: 13,
        backgroundImage: NetworkImage(photoUrl),
        onBackgroundImageError: (_, _) {},
      );
    });
  }

  Widget _buildChatsIconWithBadge(
      BuildContext context,
      Widget iconWidget,
      ) {
    return Obx(() {
      final currentUserId =
          Get.find<AuthController>().currentUser.value?.uid;

      final conversations =
          Get.find<ConversationController>().conversations;

      final unreadCount = currentUserId == null
          ? 0
          : conversations.fold<int>(
        0,
            (total, conversation) =>
        total +
            (conversation.unreadCounts[currentUserId] ?? 0),
      );

      return Stack(
        clipBehavior: Clip.none,
        children: [
          iconWidget,
          if (unreadCount > 0)
            Positioned(
              right: -12,
              top: -9,
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: 17,
                  minHeight: 17,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
