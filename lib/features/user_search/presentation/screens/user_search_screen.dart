
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../chats/presentation/bindings/conversation_binding.dart';
import '../controllers/user_search_controller.dart';
import 'public_profile_screen.dart';

class UserSearchScreen extends GetView<UserSearchController> {
  const UserSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 54,
        title: const Text(
          'Find People',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Connect with people',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Search for friends using their username.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 18),

              // Username search field.
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: controller.searchUser,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Enter username',
                  hintStyle: theme.textTheme.bodySmall,
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _searchController.clear();
                      controller.clearSearch();
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 19,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 11),

              // Search button.
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: () {
                    controller.searchUser(_searchController.text);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Search'),
                ),
              ),
              const SizedBox(height: 20),

              // Search status and results.
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (controller.errorMessage.value != null) {
                    return Center(
                      child: Text(
                        controller.errorMessage.value!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    );
                  }

                  final user = controller.searchResult.value;

                  if (user != null) {
                    return Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        height: 70,
                        child: Card(
                          margin: EdgeInsets.zero,
                          color: isDark
                              ? AppColors.darkCard
                              : AppColors.lightCard,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Get.to(
                                    () => PublicProfileScreen(user: user),
                                binding: ConversationBinding(),
                              );
                            },
                            child: ListTile(
                              dense: true,
                              visualDensity: const VisualDensity(
                                vertical: -1,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              leading: CircleAvatar(
                                radius: 21,
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  user.username[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.darkBackground,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                user.displayName ?? user.username,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '@${user.username}',
                                style: theme.textTheme.bodySmall,
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline_rounded,
                          size: 48,
                          color: isDark
                              ? AppColors.darkSecondaryText
                              : AppColors.lightSecondaryText,
                        ),
                        const SizedBox(height: 9),
                        Text(
                          'Find your friends on Vibely',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Manages the text entered in the search field.
final TextEditingController _searchController = TextEditingController();
