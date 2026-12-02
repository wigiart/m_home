import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:m_home/appliance_models.dart';
import 'package:m_home/switch_management_widgets.dart';

void main() {
  group('Appliance Presets & Icons', () {
    test('Contains all 15 user requested appliance presets', () {
      expect(k15AppliancePresets.length, 15);

      final expected = [
        (number: 1, name: 'Ceiling Fan', subtitle: 'Fan 1', suffix: 'fan_1'),
        (number: 2, name: 'Tube Light', subtitle: 'Light 1', suffix: 'light_1'),
        (number: 3, name: 'LED Bulb', subtitle: 'Light 2', suffix: 'light_2'),
        (
          number: 4,
          name: 'Bedroom Light',
          subtitle: 'Bedroom Light',
          suffix: 'bedroom_light',
        ),
        (
          number: 5,
          name: 'Hall Light',
          subtitle: 'Hall Light',
          suffix: 'hall_light',
        ),
        (
          number: 6,
          name: 'Kitchen Light',
          subtitle: 'Kitchen Light',
          suffix: 'kitchen_light',
        ),
        (
          number: 7,
          name: 'Exhaust Fan',
          subtitle: 'Exhaust Fan',
          suffix: 'exhaust_fan',
        ),
        (
          number: 8,
          name: 'Water Pump',
          subtitle: 'Water Pump',
          suffix: 'water_pump',
        ),
        (number: 9, name: 'TV', subtitle: 'TV', suffix: 'tv'),
        (number: 10, name: 'Air Conditioner', subtitle: 'AC', suffix: 'ac'),
        (number: 11, name: 'Geyser', subtitle: 'Geyser', suffix: 'geyser'),
        (
          number: 12,
          name: 'Night Lamp',
          subtitle: 'Night Lamp',
          suffix: 'night_lamp',
        ),
        (
          number: 13,
          name: 'Outdoor Light',
          subtitle: 'Outdoor Light',
          suffix: 'outdoor_light',
        ),
        (
          number: 14,
          name: 'Decorative Light',
          subtitle: 'Decoration Light',
          suffix: 'decoration_light',
        ),
        (
          number: 15,
          name: 'Socket',
          subtitle: 'Power Socket',
          suffix: 'power_socket',
        ),
      ];

      for (int i = 0; i < 15; i++) {
        final p = k15AppliancePresets[i];
        final exp = expected[i];
        expect(p.number, exp.number);
        expect(p.name, exp.name);
        expect(p.defaultSubtitle, exp.subtitle);
        expect(p.defaultTopicSuffix, exp.suffix);
        expect(p.icon, isNotNull);
      }
    });

    test('ApplianceSwitch serialization roundtrip', () {
      const original = ApplianceSwitch(
        id: 'switch_123',
        name: 'Custom Heater',
        subtitle: 'Bathroom',
        topicSuffix: 'custom_heater',
        iconKey: 'geyser',
      );

      final json = original.toJson();
      final restored = ApplianceSwitch.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.subtitle, original.subtitle);
      expect(restored.topicSuffix, original.topicSuffix);
      expect(restored.iconKey, original.iconKey);
      expect(restored.fullTopic('dev01'), 'dev01/custom_heater');
    });

    test('getApplianceIcon returns fallback for unknown key', () {
      expect(getApplianceIcon('non_existent'), Icons.toggle_on_rounded);
      expect(getApplianceIcon('ceiling_fan'), FontAwesomeIcons.fan.data);
      expect(getApplianceIcon('water_pump'), Icons.water_drop_rounded);
      expect(getApplianceIcon('geyser'), Icons.whatshot_rounded);
    });
  });

  group('Widget Tests for Switch Management', () {
    testWidgets(
      'ApplianceIconPickerDialog displays categories and selects icon',
      (tester) async {
        String? pickedKey;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    pickedKey = await ApplianceIconPickerDialog.show(
                      context,
                      initialIconKey: 'ceiling_fan',
                    );
                  },
                  child: const Text('Open Picker'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Picker'));
        await tester.pumpAndSettle();

        expect(find.text('Select Appliance Icon'), findsOneWidget);
        expect(find.text('Fans'), findsOneWidget);
        expect(find.text('Lights'), findsOneWidget);
        expect(find.text('Climate & Water'), findsOneWidget);

        // Tap on visible first icon "Ceiling Fan"
        final iconFinder = find.text('Ceiling Fan');
        expect(iconFinder, findsOneWidget);
        await tester.tap(iconFinder);
        await tester.pumpAndSettle();

        expect(pickedKey, 'ceiling_fan');
      },
    );

    testWidgets(
      'ApplianceIconPickerDialog fits a small phone with large text',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => ApplianceIconPickerDialog.show(context),
                  child: const Text('Open Picker'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Picker'));
        await tester.pumpAndSettle();

        expect(find.text('Select Appliance Icon'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Scroll the grid so more tiles get laid out and verified.
        await tester.drag(find.byType(GridView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ManageSwitchesSheet header and rows fit a small phone with large text',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final switches = [
          ApplianceSwitch.fromPreset(k15AppliancePresets.first, 'switch_1'),
          ApplianceSwitch.fromPreset(k15AppliancePresets[1], 'switch_2'),
        ];

        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: Scaffold(
              body: ManageSwitchesSheet(
                switches: switches,
                deviceId: 'TEST_DEV_1',
                onReorder: (_) {},
                onEdit: (_) {},
                onDelete: (_) {},
                onToggleFavorite: (_) {},
                onAdd: () {},
                onResetDefaults: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Manage Switches'), findsOneWidget);
        expect(find.text('Ceiling Fan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AddEditSwitchSheet validates inputs and saves switch with preset',
      (tester) async {
        ApplianceSwitch? savedSwitch;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    AddEditSwitchSheet.show(
                      context: context,
                      deviceId: 'TEST_DEV_1',
                      onSave: (sw) => savedSwitch = sw,
                    );
                  },
                  child: const Text('Add Switch'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Add Switch'));
        await tester.pumpAndSettle();

        expect(find.text('Add New Switch'), findsOneWidget);
        expect(find.text('Quick Appliance Presets'), findsOneWidget);

        // Select preset 1: Ceiling Fan (visible immediately)
        final presetChip = find.text('1. Ceiling Fan');
        expect(presetChip, findsOneWidget);
        await tester.tap(presetChip);
        await tester.pumpAndSettle();

        // Check fields filled
        expect(
          find.widgetWithText(TextFormField, 'Ceiling Fan'),
          findsOneWidget,
        );
        expect(find.text('Publish topic: TEST_DEV_1/fan_1'), findsOneWidget);

        // Scroll the bottom sheet to make the save button visible, then tap it
        final addSwitchButton = find.text('Add Switch').last;
        await tester.ensureVisible(addSwitchButton);
        await tester.pumpAndSettle();
        await tester.tap(addSwitchButton);
        await tester.pumpAndSettle();

        expect(savedSwitch, isNotNull);
        expect(savedSwitch!.name, 'Ceiling Fan');
        expect(savedSwitch!.subtitle, 'Fan 1');
        expect(savedSwitch!.topicSuffix, 'fan_1');
        expect(savedSwitch!.iconKey, 'ceiling_fan');
      },
    );
  });
}
