
import 'package:get/get.dart';

import '../../core/theme/theme_controller.dart';

import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';

import '../../features/splash/presentation/screens/splash_screen.dart';

import '../../features/chats/presentation/bindings/conversation_binding.dart';

import '../../features/profile/presentation/bindings/profile_binding.dart';

import '../../features/user_search/presentation/bindings/user_search_binding.dart';
import '../../features/user_search/presentation/screens/user_search_screen.dart';

import '../navigation/navigation_binding.dart';
import '../navigation/navigation_shell.dart';

import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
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
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const NavigationShell(),
      bindings: [
        NavigationBinding(),
        ProfileBinding(),
        ConversationBinding(),
      ],
    ),
    GetPage(
      name: AppRoutes.userSearch,
      page: () => const UserSearchScreen(),
      binding: UserSearchBinding(),
      transition: Transition.downToUp,
      transitionDuration: const Duration(milliseconds: 150),
    ),
  ];
}
