
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/theme_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final preferences = Get.find<SharedPreferences>();

    Get.put(
      ThemeController(preferences: preferences),
      permanent: true,
    );
  }
}
