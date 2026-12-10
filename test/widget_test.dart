
import 'package:flutter_test/flutter_test.dart';
import 'package:vibely/app/app.dart';
void main() {
  testWidgets('Vibely app launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const VibelyApp());

    expect(find.text('Vibely'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
