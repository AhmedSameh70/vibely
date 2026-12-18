import '../../../chats/presentation/bindings/conversation_binding.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'public_profile_screen.dart';
import '../../../../core/theme/app_colors.dart';
import '../controllers/user_search_controller.dart';


class UserSearchScreen extends GetView<UserSearchController> {
  const UserSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find People'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Connect with people',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Search for friends using their username.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Username search field.
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: controller.searchUser,
                decoration: InputDecoration(
                  hintText: 'Enter username',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _searchController.clear();
                      controller.clearSearch();
                    },
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Search button.
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    controller.searchUser(_searchController.text);
                  },
                  child: const Text('Search'),
                ),
              ),
              const SizedBox(height: 28),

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
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 15,
                        ),
                      ),
                    );
                  }

                  final user = controller.searchResult.value;

                  if (user != null) {
                    return Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        height: 82,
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
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  user.username[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.darkBackground,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(user.displayName ?? user.username),
                              subtitle: Text('@${user.username}'),
                              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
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
                          Icons.people_outline,
                          size: 64,
                          color: isDark
                              ? AppColors.darkSecondaryText
                              : AppColors.lightSecondaryText,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Find your friends on Vibely',
                          style: Theme.of(context).textTheme.bodyLarge,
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
