
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  final SharedPreferences preferences;

  ThemeController({required this.preferences});

  static const String _themeKey = 'is_dark_mode';

  late final Rx<ThemeMode> themeMode;

  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  @override
  void onInit() {
    super.onInit();

    final isDark = preferences.getBool(_themeKey) ?? true;

    themeMode = (isDark ? ThemeMode.dark : ThemeMode.light).obs;
  }

  Future<void> toggleTheme() async {
    final newMode = isDarkMode
        ? ThemeMode.light
        : ThemeMode.dark;

    themeMode.value = newMode;

    Get.changeThemeMode(newMode);

    await preferences.setBool(
      _themeKey,
      newMode == ThemeMode.dark,
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    themeMode.value = mode;

    Get.changeThemeMode(mode);

    await preferences.setBool(
      _themeKey,
      mode == ThemeMode.dark,
    );
  }
}
