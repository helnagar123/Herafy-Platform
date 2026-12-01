import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/features/home/controllers/home_controller.dart';
import 'package:flutter_application_1/features/home/models/home_state.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  group('HomeState', () {
    test('serializes and copies cleanly', () {
      const state = HomeState(counter: 3);
      final json = state.toJson();

      expect(HomeState.fromJson(json), state);
      expect(state.copyWith(counter: 7).counter, 7);
    });
  });

  group('HomeController', () {
    test('increments and resets counter', () {
      final controller = HomeController();
      addTearDown(controller.dispose);

      expect(controller.counter, 0);

      controller.increment();
      expect(controller.counter, 1);

      controller.reset();
      expect(controller.counter, 0);
    });
  });

  testWidgets('Counter increments and resets smoke test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });
}
