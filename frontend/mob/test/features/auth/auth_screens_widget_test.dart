import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinput/pinput.dart';

import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';
import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/auth_state.dart';
import 'package:flutter_application_1/features/auth/models/auth_user.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';
import 'package:flutter_application_1/features/auth/views/admin_unsupported_screen.dart';
import 'package:flutter_application_1/features/auth/views/forgot_password_screen.dart';
import 'package:flutter_application_1/features/auth/views/login_screen.dart';
import 'package:flutter_application_1/features/auth/views/otp_verification_screen.dart';
import 'package:flutter_application_1/features/auth/views/password_reset_success_screen.dart';
import 'package:flutter_application_1/features/auth/views/register_screen.dart';
import 'package:flutter_application_1/features/auth/views/reset_password_screen.dart';
import 'package:flutter_application_1/features/shell/views/client_shell_screen.dart';
import 'package:flutter_application_1/features/shell/views/provider_shell_screen.dart';
import 'package:flutter_application_1/main.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

Widget _wrapRtl(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: child,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const LoginRequest(phone: '01019482731', password: 'Password1'),
    );
    registerFallbackValue(
      const ResendOtpRequest(
        phone: '01019482731',
        purpose: OtpPurpose.registration,
      ),
    );
  });

  late _MockAuthRepository repository;
  late InMemoryStorageService storage;

  setUp(() {
    repository = _MockAuthRepository();
    storage = InMemoryStorageService();
  });

  group('LoginScreen validation, states, and accessibility', () {
    testWidgets(
      'shows Egyptian phone error, toggles password visibility, and preserves input on failure',
      (WidgetTester tester) async {
        when(() => repository.login(any())).thenThrow(
          const ApiException('Invalid', type: ApiErrorType.unauthorized),
        );

        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(_wrapRtl(LoginScreen(controller: controller)));
        await tester.pumpAndSettle();

        // Invalid phone triggers exact Arabic message.
        await tester.enterText(
          find.byKey(const Key('login_phone_field')),
          '01012',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pump();

        expect(
          find.text(
            'يرجى إدخال رقم هاتف مصري صحيح يبدأ بـ 010 أو 011 أو 012 أو 015',
          ),
          findsOneWidget,
        );
        expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);
        verifyNever(() => repository.login(any()));

        // Password eye toggle updates semantic tooltip.
        expect(find.byTooltip('إظهار كلمة المرور'), findsOneWidget);
        await tester.tap(find.byTooltip('إظهار كلمة المرور'));
        await tester.pump();
        expect(find.byTooltip('إخفاء كلمة المرور'), findsOneWidget);

        // Valid input failing with 401 preserves entered phone and renders banner.
        await tester.enterText(
          find.byKey(const Key('login_phone_field')),
          '01019482731',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'WrongPass1',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.text('بيانات الدخول غير صحيحة'), findsOneWidget);
        expect(find.text('01019482731'), findsOneWidget);
      },
    );

    testWidgets(
      'disables submit button and renders loading indicator while in flight',
      (WidgetTester tester) async {
        final completer = Completer<AuthOperationResult>();
        when(() => repository.login(any())).thenAnswer((_) => completer.future);

        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(_wrapRtl(LoginScreen(controller: controller)));
        await tester.enterText(
          find.byKey(const Key('login_phone_field')),
          '01019482731',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'Password1',
        );

        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pump();

        expect(find.text('جاري تسجيل الدخول...'), findsOneWidget);
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pump();
        verify(() => repository.login(any())).called(1);

        completer.complete(
          const AuthOperationResult(
            session: AuthSession(
              accessToken: 'tok',
              user: AuthUser(
                id: 'u',
                phone: '01019482731',
                role: UserRole.client,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      },
    );
  });

  group('RegisterScreen mutually exclusive RoleSelector & validation', () {
    testWidgets(
      'enforces single selected role and validates password confirmation',
      (WidgetTester tester) async {
        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _wrapRtl(RegisterScreen(controller: controller)),
        );
        await tester.pumpAndSettle();

        // Switch to Service Provider card.
        await tester.tap(find.byKey(const Key('role_card_provider')));
        await tester.pump();

        await tester.enterText(
          find.byKey(const Key('register_phone_field')),
          '01112345678',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'Herafy12',
        );
        await tester.enterText(
          find.byKey(const Key('register_confirm_password_field')),
          'Mismatch1',
        );

        await tester.ensureVisible(
          find.byKey(const Key('register_submit_btn')),
        );
        await tester.tap(find.byKey(const Key('register_submit_btn')));
        await tester.pump();

        expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
      },
    );
  });

  group('OtpVerificationScreen LTR boxes, countdown, and error states', () {
    testWidgets('renders 6 LTR boxes, countdown timer, and resend activation', (
      WidgetTester tester,
    ) async {
      when(() => repository.resendOtp(any())).thenAnswer((_) async {});

      final controller = AuthController(
        repository: repository,
        storage: storage,
        initialState: const AuthState(
          status: AuthStatus.unauthenticated,
          pendingVerification: PendingOtpVerification(
            phone: '01019482731',
            purpose: OtpPurpose.registration,
          ),
          otpResendSecondsRemaining: 45,
          failure: AuthFailure.otpExpired(),
        ),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrapRtl(OtpVerificationScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('otp_pinput')), findsOneWidget);
      final pinputWidget = tester.widget<Pinput>(find.byType(Pinput));
      expect(pinputWidget.length, 6);
      expect(pinputWidget.pinAnimationType, PinAnimationType.fade);
      expect(
        pinputWidget.focusedPinTheme?.margin,
        const EdgeInsets.only(top: 0, bottom: 6),
      );
      expect(
        pinputWidget.submittedPinTheme?.margin,
        const EdgeInsets.only(top: 3, bottom: 3),
      );
      expect(find.text('00:45'), findsOneWidget);
      expect(find.text('انتهت صلاحية رمز التحقق (OTP)'), findsOneWidget);

      // Verify Pinput lives inside LTR Directionality even in RTL app.
      final otpDirection = Directionality.of(
        tester.element(find.byKey(const Key('otp_pinput'))),
      );
      expect(otpDirection, TextDirection.ltr);

      // Incomplete OTP (with Arabic-Indic digits normalized) shows validation error.
      await tester.enterText(find.byKey(const Key('otp_pinput')), '١٢٣');
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.byKey(const Key('otp_submit_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        find.text('يرجى إدخال رمز التحقق المكون من 6 أرقام'),
        findsOneWidget,
      );
    });
  });

  group('Responsive Android viewports & touch target verification (375x667, 412x915, keyboard inset)', () {
    final viewports = <Size>[
      const Size(375, 667),
      const Size(412, 915),
      const Size(375, 420),
    ];

    for (final viewport in viewports) {
      testWidgets(
        'all Module 1 screens render without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (WidgetTester tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          final controller = AuthController(
            repository: repository,
            storage: storage,
            initialState: const AuthState(
              status: AuthStatus.unauthenticated,
              pendingVerification: PendingOtpVerification(
                phone: '01019482731',
                purpose: OtpPurpose.registration,
              ),
              otpResendSecondsRemaining: 60,
            ),
          );
          addTearDown(controller.dispose);

          final screens = <Widget>[
            LoginScreen(controller: controller),
            RegisterScreen(controller: controller),
            OtpVerificationScreen(controller: controller),
            ForgotPasswordScreen(controller: controller),
            ResetPasswordScreen(controller: controller),
            PasswordResetSuccessScreen(controller: controller),
            AdminUnsupportedScreen(controller: controller),
            ClientShellScreen(userPhone: '01019482731', onLogout: () {}),
            ProviderShellScreen(userPhone: '01024859120', onLogout: () {}),
          ];

          for (final screen in screens) {
            await tester.pumpWidget(_wrapRtl(screen));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'Layout overflow on ${screen.runtimeType}',
            );
          }

          // Verify touch target heights on Login CTA & ClientShell bottom nav.
          await tester.pumpWidget(
            _wrapRtl(LoginScreen(controller: controller)),
          );
          await tester.pumpAndSettle();
          final loginBtnSize = tester.getSize(
            find.byKey(const Key('login_submit_btn')),
          );
          expect(loginBtnSize.height, greaterThanOrEqualTo(48.0));

          await tester.pumpWidget(
            _wrapRtl(
              ClientShellScreen(userPhone: '01019482731', onLogout: () {}),
            ),
          );
          await tester.pumpAndSettle();
          final navTabSize = tester.getSize(
            find.byKey(const Key('shell_tab_0')),
          );
          expect(navTabSize.height, greaterThanOrEqualTo(64.0));
          expect(navTabSize.width, greaterThanOrEqualTo(44.0));
        },
      );
    }
  });

  testWidgets('PhoneNotVerified alert action triggers OTP verification route', (
    WidgetTester tester,
  ) async {
    when(() => repository.login(any())).thenThrow(
      const ApiException(
        'Phone unverified',
        statusCode: 403,
        type: ApiErrorType.forbidden,
        errorCode: 'PHONE_NOT_VERIFIED',
      ),
    );
    when(() => repository.resendOtp(any())).thenAnswer((_) async {});

    final controller = AuthController(
      repository: repository,
      storage: storage,
      initialState: const AuthState(status: AuthStatus.unauthenticated),
      otpCooldownSeconds: 0,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MyApp(authController: controller, initialLocation: AppRoutes.login),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_phone_field')),
      '01019482731',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'Password1',
    );
    await tester.tap(find.byKey(const Key('login_submit_btn')));
    await tester.pumpAndSettle();

    expect(find.text('رقم الهاتف غير موثق بعد'), findsOneWidget);
    await tester.tap(find.text('إرسال رمز التحقق'));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد رقم الهاتف (SMS)'), findsOneWidget);
  });
}
