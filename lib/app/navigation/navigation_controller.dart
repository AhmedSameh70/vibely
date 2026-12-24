
import 'package:get/get.dart';

class NavigationController extends GetxController {
  // Left-to-right order.
  static const int chatsIndex = 0;
  static const int contactsIndex = 1;
  static const int profileIndex = 2;
  static const int settingsIndex = 3;

  // Chats is the default screen.
  final RxInt selectedIndex = chatsIndex.obs;

  void changeTab(int index) {
    if (index < chatsIndex || index > settingsIndex) {
      return;
    }

    selectedIndex.value = index;
  }
}
