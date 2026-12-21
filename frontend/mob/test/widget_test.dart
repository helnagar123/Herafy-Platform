import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/services/storage_service.dart';
import 'package:flutter_application_1/features/home/controllers/home_controller.dart';
import 'package:flutter_application_1/features/home/models/home_state.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  group('HomeState (regression)', () {
    test('serializes and copies cleanly', () {
      const state = HomeState(counter: 3);
      final json = state.toJson();

      expect(HomeState.fromJson(json), state);
      expect(state.copyWith(counter: 7).counter, 7);
    });
  });

  group('HomeController (regression)', () {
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

  testWidgets('MyApp boots unauthenticated into Arabic RTL LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(storageService: InMemoryStorageService()));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);

    final directionality = Directionality.of(
      tester.element(find.text('تسجيل الدخول إلى حرفي')),
    );
    expect(directionality, TextDirection.rtl);
  });
}
