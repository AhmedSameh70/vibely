
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vibely/app/app.dart';
import 'package:vibely/core/theme/theme_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    final preferences = await SharedPreferences.getInstance();

    Get.put<ThemeController>(
      ThemeController(preferences: preferences),
    );
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Vibely splash screen displays successfully',
          (WidgetTester tester) async {
        await tester.pumpWidget(const VibelyApp());

        // Render the initial splash screen without completing its animation.
        await tester.pump();

        expect(find.text('Vibely'), findsOneWidget);
      });
}
