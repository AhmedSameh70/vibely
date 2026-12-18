
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  final SharedPreferences preferences;

  ThemeController({required this.preferences});

  static const String _themeKey = 'app_theme_mode';

  late final Rx<ThemeMode> themeMode;

  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  @override
  void onInit() {
    super.onInit();

    // Restore the previously selected theme.
    final savedMode = preferences.getString(_themeKey);

    themeMode = _getThemeMode(savedMode).obs;
  }

  ThemeMode _getThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    themeMode.value = mode;

    Get.changeThemeMode(mode);

    await preferences.setString(
      _themeKey,
      mode.name,
    );
  }

  Future<void> toggleTheme() async {
    final newMode = isDarkMode
        ? ThemeMode.light
        : ThemeMode.dark;

    await setTheme(newMode);
  }
}
