
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../authentication/presentation/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;

  const ProfileScreen({
    super.key,
    this.userId,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileController _profileController;
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();

    _profileController = Get.find<ProfileController>();
    _authController = Get.find<AuthController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final uid =
          widget.userId ?? _authController.currentUser.value?.uid;

      if (uid != null && uid.isNotEmpty) {
        _profileController.loadUserProfile(uid);
      }
    });
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Widget _buildProfileHeader(BuildContext context) {
    final theme = Theme.of(context);
    final user = _profileController.userProfile.value;

    final displayName = user?.displayName?.trim();
    final username = user?.username ?? '';

    final title = displayName != null && displayName.isNotEmpty
        ? displayName
        : username.isNotEmpty
        ? '@$username'
        : 'Vibely User';

    final photoUrl = user?.photoUrl?.trim() ?? '';

    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: theme.colorScheme.primaryContainer,
          backgroundImage:
          photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
          child: photoUrl.isEmpty
              ? Icon(
            Icons.person_rounded,
            size: 42,
            color: theme.colorScheme.primary,
          )
              : null,
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        if (username.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            '@$username',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.40),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: theme.colorScheme.primary,
            size: 19,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context) {
    final user = _profileController.userProfile.value;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final username = user.username ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildProfileHeader(context),

          const SizedBox(height: 20),

          Text(
            'Account Information',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          _buildInfoTile(
            context: context,
            icon: Icons.person_outline_rounded,
            title: 'Display Name',
            value: user.displayName?.trim().isNotEmpty == true
                ? user.displayName!.trim()
                : 'Not set',
          ),

          const SizedBox(height: 7),

          _buildInfoTile(
            context: context,
            icon: Icons.alternate_email_rounded,
            title: 'Username',
            value: username.isNotEmpty ? '@$username' : 'Not set',
          ),

          const SizedBox(height: 7),

          _buildInfoTile(
            context: context,
            icon: Icons.email_outlined,
            title: 'Email Address',
            value: user.email,
          ),

          const SizedBox(height: 7),

          _buildInfoTile(
            context: context,
            icon: Icons.calendar_today_outlined,
            title: 'Member Since',
            value: _formatDate(user.createdAt),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 54,
        title: const Text(
          'Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Obx(() {
        if (_profileController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (_profileController.errorMessage.value != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 40,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _profileController.errorMessage.value!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      final uid = widget.userId ??
                          _authController.currentUser.value?.uid;

                      if (uid != null && uid.isNotEmpty) {
                        _profileController.loadUserProfile(uid);
                      }
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }

        if (_profileController.userProfile.value == null) {
          return const Center(
            child: Text('Profile information is unavailable.'),
          );
        }

        return _buildProfileContent(context);
      }),
    );
  }
}
