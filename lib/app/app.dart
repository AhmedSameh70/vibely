
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import '../features/authentication/presentation/screens/login_screen.dart';

class VibelyApp extends StatelessWidget {
  const VibelyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(
          () => GetMaterialApp(
        debugShowCheckedModeBanner: false,

        title: 'Vibely',

        theme: AppTheme.light,
        darkTheme: AppTheme.dark,

        themeMode: themeController.themeMode.value,

        home: LoginScreen(
          isDark: themeController.isDarkMode,
          onToggleTheme: themeController.toggleTheme,
        ),
      ),
    );
  }
}
