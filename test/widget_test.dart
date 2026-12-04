
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:getitdone/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Todo app displays correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const WidgetApp());
    await tester.pumpAndSettle();

    // Check the app title
    expect(find.text('TODO LIST'), findsOneWidget);

    // Check the task input
    expect(
      find.text('Add a task and press Enter'),
      findsOneWidget,
    );
  });

  testWidgets('User can add a task', (WidgetTester tester) async {
    await tester.pumpWidget(const WidgetApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Complete my project',
    );

    await tester.testTextInput.receiveAction(
      TextInputAction.done,
    );

    await tester.pumpAndSettle();

    expect(find.text('Complete my project'), findsOneWidget);
  });
}
