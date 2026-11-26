import 'package:flutter/material.dart';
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

  testWidgets('menu opens smoothly without overflow on small screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final menuButton = find.byTooltip('Menu');
    expect(menuButton, findsOneWidget);
    await tester.tap(menuButton);
    await tester.pumpAndSettle();

    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Manage Switches'), findsOneWidget);
    expect(find.text('Connection Configuration'), findsOneWidget);
    expect(find.text('About M HOME'), findsOneWidget);
  });
}
