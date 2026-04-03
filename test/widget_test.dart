import 'package:debtquest/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows firebase setup screen when config is missing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const DebtQuestApp(
          firebaseInitializationError: 'Missing Firebase config'),
    );

    expect(find.text('Firebase setup is incomplete'), findsOneWidget);
  });
}
