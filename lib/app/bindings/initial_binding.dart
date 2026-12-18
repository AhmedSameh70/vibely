// Provides centralized access to Cloud Firestore.
import '../../core/services/firestore_service.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/theme_controller.dart';
import '../../features/authentication/presentation/bindings/auth_binding.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final preferences = Get.find<SharedPreferences>();

    Get.put(
      ThemeController(preferences: preferences),
      permanent: true,
    );

    // Register FirestoreService as a permanent dependency.
    // This makes the database service available throughout the app.
    Get.put<FirestoreService>(
      FirestoreService(),
      permanent: true,
    );

    AuthBinding().dependencies();
  }
}
