import 'package:flutter_test/flutter_test.dart';
import 'package:m_home/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders the dashboard header and setup card', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('M HOME'), findsOneWidget);
    expect(find.text('M2N IoT'), findsOneWidget);
    expect(find.text('Connect your home'), findsOneWidget);
    expect(find.text('Add Device Connection'), findsOneWidget);
  });
}
