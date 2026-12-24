
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../authentication/presentation/controllers/auth_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showComingSoon(String feature) {
    Get.snackbar(
      feature,
      'This feature will be available in a future update.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(14),
    );
  }



  Future<void> _confirmLogout() async {
    final theme = Get.theme;

    final confirmed = await Get.dialog<bool>(
      Dialog(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.logout_rounded,
                  size: 21,
                  color: theme.colorScheme.error,
                ),
              ),

              const SizedBox(height: 17),

              Text(
                'Log Out?',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Are you sure you want to log out of your Vibely account?',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.onSurface,
                        side: BorderSide(
                          color: theme.dividerColor.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: FilledButton(
                      onPressed: () => Get.back(result: true),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.error,
                        foregroundColor: theme.colorScheme.onError,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Log Out'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    if (confirmed != true) return;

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



  Future<void> _confirmDeleteAccount() async {
    Get.snackbar(
      'Delete Account',
      'Account deletion will be implemented in a future update.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(14),
    );
  }

  Widget _buildSectionTitle(
      BuildContext context,
      String title,
      ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      onTap: onTap,
      dense: true,
      visualDensity: const VisualDensity(vertical: -1),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 0,
      ),
      minLeadingWidth: 36,
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: (iconColor ?? theme.colorScheme.primary)
              .withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: iconColor ?? theme.colorScheme.primary,
        ),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: titleColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 11,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: trailing ??
          Icon(
            Icons.chevron_right_rounded,
            size: 19,
            color: theme.colorScheme.onSurfaceVariant,
          ),
    );
  }

  Widget _buildSettingsGroup({
    required BuildContext context,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    final theme = Theme.of(context);

    return Divider(
      height: 1,
      thickness: 0.6,
      indent: 58,
      endIndent: 12,
      color: theme.dividerColor.withValues(alpha: 0.25),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, title),
        _buildSettingsGroup(
          context: context,
          children: children,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
        children: [
          Text(
            'Manage your account and customize your experience.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 18),

          // ACCOUNT
          _buildSection(
            context: context,
            title: 'ACCOUNT',
            children: [
              _buildSettingsTile(
                context: context,
                icon: Icons.person_outline_rounded,
                title: 'Profile',
                subtitle: 'View your personal information',
                onTap: () {
                  _showComingSoon(
                    'Profile',
                  );
                },
              ),
              _buildDivider(context),
              _buildSettingsTile(
                context: context,
                icon: Icons.edit_outlined,
                title: 'Edit Profile',
                subtitle: 'Update your name and profile details',
                onTap: () => _showComingSoon('Edit Profile'),
              ),
              _buildDivider(context),
              _buildSettingsTile(
                context: context,
                icon: Icons.lock_outline_rounded,
                title: 'Change Password',
                subtitle: 'Update your account password',
                onTap: () => _showComingSoon('Change Password'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // PRIVACY & SECURITY
          _buildSection(
            context: context,
            title: 'PRIVACY & SECURITY',
            children: [
              _buildSettingsTile(
                context: context,
                icon: Icons.block_rounded,
                title: 'Blocked Users',
                subtitle: 'Manage users you have blocked',
                onTap: () => _showComingSoon('Blocked Users'),
              ),
              _buildDivider(context),
              _buildSettingsTile(
                context: context,
                icon: Icons.shield_outlined,
                title: 'Privacy Settings',
                subtitle: 'Control your privacy preferences',
                onTap: () => _showComingSoon('Privacy Settings'),
              ),
              _buildDivider(context),
              _buildSettingsTile(
                context: context,
                icon: Icons.security_rounded,
                title: 'Security',
                subtitle: 'Manage your account security',
                onTap: () => _showComingSoon('Security'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // NOTIFICATIONS
          _buildSection(
            context: context,
            title: 'NOTIFICATIONS',
            children: [
              _buildSettingsTile(
                context: context,
                icon: Icons.notifications_outlined,
                title: 'Message Notifications',
                subtitle: 'Manage message alerts',
                onTap: () => _showComingSoon('Message Notifications'),
              ),
              _buildDivider(context),
              _buildSettingsTile(
                context: context,
                icon: Icons.volume_up_outlined,
                title: 'Sound & Vibration',
                subtitle: 'Customize notification sounds',
                onTap: () => _showComingSoon('Sound & Vibration'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // APPEARANCE
          _buildSection(
            context: context,
            title: 'APPEARANCE',
            children: [
              Obx(() {
                final isDark = themeController.isDarkMode;

                return _buildSettingsTile(
                  context: context,
                  icon: isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  title: 'Dark Mode',
                  subtitle: isDark
                      ? 'Dark appearance is enabled'
                      : 'Light appearance is enabled',
                  onTap: themeController.toggleTheme,
                  trailing: Switch.adaptive(
                    value: isDark,
                    onChanged: (_) => themeController.toggleTheme(),
                  ),
                );
              }),
              _buildDivider(context),
              _buildSettingsTile(
                context: context,
                icon: Icons.palette_outlined,
                title: 'Theme Preferences',
                subtitle: 'More appearance options',
                onTap: () => _showComingSoon('Theme Preferences'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ABOUT
          _buildSection(
            context: context,
            title: 'ABOUT',
            children: [
              _buildSettingsTile(
                context: context,
                icon: Icons.info_outline_rounded,
                title: 'About Vibely',
                subtitle: 'Learn more about Vibely',
                onTap: () => _showComingSoon('About Vibely'),
              ),
              _buildDivider(context),
              _buildSettingsTile(
                context: context,
                icon: Icons.description_outlined,
                title: 'Terms & Privacy Policy',
                subtitle: 'Read our terms and policies',
                onTap: () => _showComingSoon('Terms & Privacy Policy'),
              ),
              _buildDivider(context),
              _buildSettingsTile(
                context: context,
                icon: Icons.phone_android_rounded,
                title: 'App Version',
                subtitle: 'Vibely • Version information',
                onTap: () => _showComingSoon('App Version'),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // LOG OUT
          _buildSection(
            context: context,
            title: 'ACCOUNT ACTIONS',
            children: [
              _buildSettingsTile(
                context: context,
                icon: Icons.logout_rounded,
                title: 'Log Out',
                subtitle: 'Sign out of your account',
                iconColor: theme.colorScheme.error,
                titleColor: theme.colorScheme.error,
                onTap: _confirmLogout,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // DANGER ZONE
          _buildSection(
            context: context,
            title: 'DANGER ZONE',
            children: [
              _buildSettingsTile(
                context: context,
                icon: Icons.delete_outline_rounded,
                title: 'Delete Account',
                subtitle: 'Permanently delete your account and data',
                iconColor: theme.colorScheme.error,
                titleColor: theme.colorScheme.error,
                onTap: _confirmDeleteAccount,
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Center(
            child: Text(
              'Vibely',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Center(
            child: Text(
              'Your conversations, your space.',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
