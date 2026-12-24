
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/firestore_service.dart';
import '../../core/theme/theme_controller.dart';
import '../../features/authentication/presentation/bindings/auth_binding.dart';
import '../../features/notifications/data/services/push_notification_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final preferences = Get.find<SharedPreferences>();

    Get.put(
      ThemeController(preferences: preferences),
      permanent: true,
    );

    Get.put<FirestoreService>(
      FirestoreService(),
      permanent: true,
    );

    // Register Push Notification Service.
    Get.put<PushNotificationService>(
      PushNotificationService(),
      permanent: true,
    );

    AuthBinding().dependencies();
  }
}
