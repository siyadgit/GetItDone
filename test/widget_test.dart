
import 'package:flutter_test/flutter_test.dart';
import 'package:getitdone/windows/main_window.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('GetItDone app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const TasklistApp());
    await tester.pumpAndSettle();

    expect(find.text('Tasks'), findsWidgets);
  });
}
