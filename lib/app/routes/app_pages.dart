
import 'package:get/get.dart';
import '../../features/chats/presentation/bindings/conversation_binding.dart';
import '../../core/theme/theme_controller.dart';

import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';

import '../../features/chats/presentation/screens/home_screen.dart';

import '../../features/profile/presentation/bindings/profile_binding.dart';

import '../../features/user_search/presentation/bindings/user_search_binding.dart';
import '../../features/user_search/presentation/screens/user_search_screen.dart';

import 'app_routes.dart';

class AppPages {
  static final pages = [
    // Login Screen
    GetPage(
      name: AppRoutes.login,
      page: () {
        final themeController = Get.find<ThemeController>();

        return LoginScreen(
          onToggleTheme: themeController.toggleTheme,
          onSetTheme: themeController.setTheme,
          currentTheme: themeController.themeMode,
        );
      },
    ),

    // Register Screen
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
    ),

    // Home Screen
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      bindings: [
        ProfileBinding(),
        ConversationBinding(),
      ],
    ),

    // User Search Screen
    GetPage(
      name: AppRoutes.userSearch,
      page: () => const UserSearchScreen(),
      binding: UserSearchBinding(),
    ),
  ];
}
