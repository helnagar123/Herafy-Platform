import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';
import 'package:flutter_application_1/core/theme/app_colors.dart';
import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/core/theme/theme_controller.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_state.dart';
import 'package:flutter_application_1/features/auth/views/admin_unsupported_screen.dart';
import 'package:flutter_application_1/features/auth/views/forgot_password_screen.dart';
import 'package:flutter_application_1/features/auth/views/login_screen.dart';
import 'package:flutter_application_1/features/auth/views/otp_verification_screen.dart';
import 'package:flutter_application_1/features/auth/views/password_reset_success_screen.dart';
import 'package:flutter_application_1/features/auth/views/register_screen.dart';
import 'package:flutter_application_1/features/auth/views/reset_password_screen.dart';
import 'package:flutter_application_1/features/auth/views/splash_screen.dart';
import 'package:flutter_application_1/features/shell/views/client_shell_screen.dart';
import 'package:flutter_application_1/features/shell/views/provider_shell_screen.dart';
import 'package:flutter_application_1/main.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('ThemeController', () {
    test(
      'defaults to light, persists toggle to dark, and restores dark',
      () async {
        final storage = InMemoryStorageService();
        final controller = ThemeController(storage: storage);
        addTearDown(controller.dispose);

        expect(controller.themeMode, ThemeMode.light);
        expect(controller.isDarkMode, isFalse);

        await controller.toggleTheme();
        expect(controller.themeMode, ThemeMode.dark);
        expect(controller.isDarkMode, isTrue);
        expect(
          await storage.readString(AppConstants.themeModeStorageKey),
          'dark',
        );

        final restored = ThemeController(storage: storage);
        addTearDown(restored.dispose);
        await restored.restoreTheme();
        expect(restored.themeMode, ThemeMode.dark);
      },
    );
  });

  group('StateCurtainOverlay & Light/Dark toggle in MyApp', () {
    testWidgets(
      'drops Silk Arch Curtain and switches MyApp from Light to Warm Dark Mode',
      (WidgetTester tester) async {
        final storage = InMemoryStorageService();
        final themeController = ThemeController(storage: storage);
        final authController = AuthController(
          repository: _MockAuthRepository(),
          storage: storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
        );
        addTearDown(themeController.dispose);
        addTearDown(authController.dispose);

        await tester.pumpWidget(
          MyApp(
            authController: authController,
            themeController: themeController,
            storageService: storage,
            initialLocation: AppRoutes.login,
          ),
        );
        await tester.pumpAndSettle();

        expect(themeController.isDarkMode, isFalse);
        expect(find.byTooltip('تفعيل الوضع الداكن'), findsOneWidget);

        await tester.tap(find.byKey(const Key('theme_toggle_btn')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('تفعيل الوضع الداكن'), findsOneWidget);

        await tester.pumpAndSettle();

        expect(themeController.isDarkMode, isTrue);
        expect(find.byTooltip('تفعيل الوضع الفاتح'), findsOneWidget);

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
        expect(scaffold.backgroundColor, HerafyColors.dark.background);
      },
    );

    testWidgets(
      'StateCurtainOverlay honors disableAnimations reduced-motion preference',
      (WidgetTester tester) async {
        final curtainController = StateCurtainController();
        addTearDown(curtainController.dispose);
        var midpointCalled = false;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: MaterialApp(
              theme: AppTheme.dark,
              home: StateCurtainOverlay(
                controller: curtainController,
                child: const Scaffold(body: Text('Content')),
              ),
            ),
          ),
        );

        curtainController.trigger(
          label: 'تحديث',
          onMidpoint: () {
            midpointCalled = true;
          },
        );
        await tester.pump();

        expect(midpointCalled, isTrue);
        expect(find.text('تحديث'), findsNothing);
      },
    );
  });

  group('Warm Dark Mode responsive layout check (375x667)', () {
    testWidgets(
      'all Module 1 screens render cleanly in Warm Dark Mode without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(375, 667);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final controller = AuthController(
          repository: _MockAuthRepository(),
          storage: InMemoryStorageService(),
          initialState: const AuthState(
            status: AuthStatus.unauthenticated,
            pendingVerification: PendingEmailVerification(
              email: 'ahmed.customer@herafy.eg',
            ),
            passwordResetEmail: 'ahmed.customer@herafy.eg',
            otpResendSecondsRemaining: 55,
          ),
        );
        addTearDown(controller.dispose);

        final screens = <Widget>[
          const SplashScreen(),
          LoginScreen(controller: controller, onToggleTheme: () {}),
          RegisterScreen(controller: controller, onToggleTheme: () {}),
          OtpVerificationScreen(controller: controller, onToggleTheme: () {}),
          ForgotPasswordScreen(controller: controller, onToggleTheme: () {}),
          ResetPasswordScreen(controller: controller, onToggleTheme: () {}),
          PasswordResetSuccessScreen(controller: controller),
          AdminUnsupportedScreen(controller: controller, onToggleTheme: () {}),
          ClientShellScreen(
            userEmail: 'ahmed.customer@herafy.eg',
            userDisplayName: 'أحمد حسن',
            onLogout: () {},
            onToggleTheme: () {},
          ),
          ProviderShellScreen(
            userEmail: 'mohamed.craftsman@herafy.eg',
            userDisplayName: 'محمد علي',
            onLogout: () {},
            onToggleTheme: () {},
          ),
        ];

        for (final screen in screens) {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: ThemeMode.dark,
              locale: const Locale('ar'),
              supportedLocales: const <Locale>[Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: screen,
            ),
          );
          if (screen is SplashScreen) {
            await tester.pump(const Duration(milliseconds: 500));
          } else {
            await tester.pumpAndSettle();
          }
          expect(
            tester.takeException(),
            isNull,
            reason: 'Warm Dark Mode overflow on ${screen.runtimeType}',
          );
        }
      },
    );
  });
}
