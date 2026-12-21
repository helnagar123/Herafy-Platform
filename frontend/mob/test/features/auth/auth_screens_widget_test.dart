import 'dart:async';

import 'package:flutter/services.dart';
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
import 'package:flutter_application_1/features/auth/widgets/otp_code_input.dart';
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
      const LoginRequest(email: 'ahmed@herafy.eg', password: 'Password1'),
    );
    registerFallbackValue(
      const ResendConfirmationRequest(email: 'ahmed@herafy.eg'),
    );
    registerFallbackValue(
      const ConfirmEmailRequest(email: 'ahmed@herafy.eg', code: '482910'),
    );
    registerFallbackValue(
      const VerifyResetCodeRequest(email: 'ahmed@herafy.eg', code: '482910'),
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
      'shows email validation error, toggles password visibility, and preserves input on 401 failure',
      (WidgetTester tester) async {
        when(() => repository.login(any())).thenThrow(
          const ApiException(
            'Invalid email or password.',
            statusCode: 401,
            type: ApiErrorType.unauthorized,
          ),
        );

        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(_wrapRtl(LoginScreen(controller: controller)));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'bad-email',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pump();

        expect(find.text('يرجى إدخال بريد إلكتروني صحيح'), findsOneWidget);
        expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);
        verifyNever(() => repository.login(any()));

        expect(find.byTooltip('إظهار كلمة المرور'), findsOneWidget);
        await tester.tap(find.byTooltip('إظهار كلمة المرور'));
        await tester.pump();
        expect(find.byTooltip('إخفاء كلمة المرور'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'ahmed@herafy.eg',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'WrongPass1',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.text('بيانات الدخول غير صحيحة'), findsOneWidget);
        expect(find.text('ahmed@herafy.eg'), findsOneWidget);
      },
    );

    testWidgets(
      'disables submit button and renders loading indicator while in flight',
      (WidgetTester tester) async {
        final completer = Completer<AuthSession>();
        when(() => repository.login(any())).thenAnswer((_) => completer.future);

        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(_wrapRtl(LoginScreen(controller: controller)));
        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'ahmed@herafy.eg',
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
          const AuthSession(
            accessToken: 'tok',
            user: AuthUser(
              id: 'u',
              email: 'ahmed@herafy.eg',
              fullName: 'أحمد حسن',
              role: UserRole.client,
            ),
          ),
        );
        await tester.pumpAndSettle();
      },
    );
  });

  group('RegisterScreen mutually exclusive RoleSelector & full validation', () {
    testWidgets(
      'enforces single role, full name, email, phone, and password confirmation',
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

        await tester.tap(find.byKey(const Key('role_card_provider')));
        await tester.pump();

        await tester.enterText(
          find.byKey(const Key('register_fullname_field')),
          'محمد علي',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          'mohamed@herafy.eg',
        );
        await tester.enterText(
          find.byKey(const Key('register_phone_field')),
          '01112345678',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'A',
        );
        await tester.pump();
        expect(find.byKey(const Key('password_strength_card')), findsOneWidget);
        expect(find.text('ضعيفة'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'Herafy12',
        );
        await tester.pump();
        expect(find.text('قوية'), findsOneWidget);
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

  group('OtpVerificationScreen LTR waving-box Pinput, countdown, and errors', () {
    testWidgets(
      'renders 6 LTR waving boxes, countdown timer, and Arabic digit normalization',
      (WidgetTester tester) async {
        when(() => repository.resendConfirmation(any()))
            .thenAnswer((_) async => 'Confirmation code sent.');

        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(
            status: AuthStatus.unauthenticated,
            pendingVerification: PendingEmailVerification(
              email: 'ahmed@herafy.eg',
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
        expect(pinputWidget.onClipboardFound, isNull);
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

        final otpDirection = Directionality.of(
          tester.element(find.byKey(const Key('otp_pinput'))),
        );
        expect(otpDirection, TextDirection.ltr);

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
      },
    );

    testWidgets(
      'long-press Paste menu opens without MaterialLocalizations error and clipboard paste auto-submits',
      (WidgetTester tester) async {
        expect(
          extractOtpDigits('رمز التحقق صالح لمدة 5 دقائق: ٤٨٢٩١٠'),
          '482910',
        );

        when(() => repository.confirmEmail(any()))
            .thenAnswer((_) async => 'Email confirmed successfully.');

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (
              MethodCall methodCall,
            ) async {
              if (methodCall.method == 'Clipboard.getData') {
                return <String, dynamic>{
                  'text': 'رمز التحقق الخاص بك في حرفي هو ٤٨٢٩١٠',
                };
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(
            status: AuthStatus.unauthenticated,
            pendingVerification: PendingEmailVerification(
              email: 'ahmed@herafy.eg',
            ),
            otpResendSecondsRemaining: 50,
          ),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MyApp(
            authController: controller,
            storageService: storage,
            initialLocation: AppRoutes.otpVerification,
          ),
        );
        await tester.pumpAndSettle();

        // Long-pressing Pinput opens material_ui context menu without crashing.
        await tester.longPress(find.byKey(const Key('otp_pinput')));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);

        // Tapping 1-tap paste extracts 6 digits, auto-submits, and navigates to Login.
        await tester.tap(find.byKey(const Key('otp_paste_btn')));
        await tester.pumpAndSettle();

        final captured =
            verify(() => repository.confirmEmail(captureAny())).captured.single
                as ConfirmEmailRequest;
        expect(captured.code, '482910');
        expect(controller.state.infoMessage, isNotNull);
        expect(find.byKey(const Key('login_info_banner')), findsOneWidget);
      },
    );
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
              pendingVerification: PendingEmailVerification(
                email: 'ahmed.customer.long.address@herafy.eg',
              ),
              passwordResetEmail: 'ahmed.customer.long.address@herafy.eg',
              otpResendSecondsRemaining: 60,
            ),
          );
          addTearDown(controller.dispose);

          final stage2ResetController = AuthController(
            repository: repository,
            storage: storage,
            initialState: const AuthState(
              status: AuthStatus.unauthenticated,
              passwordResetEmail: 'ahmed.customer.long.address@herafy.eg',
              verifiedResetCode: '482910',
              otpResendSecondsRemaining: 60,
            ),
          );
          addTearDown(stage2ResetController.dispose);

          final screens = <Widget>[
            LoginScreen(controller: controller),
            RegisterScreen(controller: controller),
            OtpVerificationScreen(controller: controller),
            ForgotPasswordScreen(controller: controller),
            ResetPasswordScreen(controller: controller),
            ResetPasswordScreen(controller: stage2ResetController),
            PasswordResetSuccessScreen(controller: controller),
            AdminUnsupportedScreen(controller: controller),
            ClientShellScreen(
              userEmail: 'ahmed.customer.long.address@herafy.eg',
              userDisplayName: 'أحمد حسن',
              onLogout: () {},
            ),
            ProviderShellScreen(
              userEmail: 'mohamed.craftsman@herafy.eg',
              userDisplayName: 'محمد علي',
              onLogout: () {},
            ),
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
              ClientShellScreen(
                userEmail: 'ahmed@herafy.eg',
                userDisplayName: 'أحمد حسن',
                onLogout: () {},
              ),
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

  testWidgets('EmailNotVerified alert action triggers OTP verification route', (
    WidgetTester tester,
  ) async {
    when(() => repository.login(any())).thenThrow(
      const ApiException(
        'Email is not confirmed. Please confirm your email before logging in.',
        statusCode: 401,
        type: ApiErrorType.unauthorized,
      ),
    );
    when(() => repository.resendConfirmation(any()))
        .thenAnswer((_) async => 'Confirmation code sent.');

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
      find.byKey(const Key('login_email_field')),
      'ahmed@herafy.eg',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'Password1',
    );
    await tester.tap(find.byKey(const Key('login_submit_btn')));
    await tester.pumpAndSettle();

    expect(find.text('البريد الإلكتروني غير مؤكد بعد'), findsOneWidget);
    await tester.tap(find.text('إرسال رمز التحقق'));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد البريد الإلكتروني'), findsWidgets);
  });

  testWidgets(
    'ResetPasswordScreen Stage 1 blocks invalid OTP, unlocks Stage 2 with PasswordStrengthIndicator on 200, and lets user change code',
    (WidgetTester tester) async {
      when(
        () => repository.verifyResetCode(
          any(
            that: isA<VerifyResetCodeRequest>().having(
              (VerifyResetCodeRequest r) => r.code,
              'code',
              '000000',
            ),
          ),
        ),
      ).thenThrow(
        const ApiException(
          'Invalid or expired reset code.',
          statusCode: 400,
          type: ApiErrorType.validation,
        ),
      );
      when(
        () => repository.verifyResetCode(
          any(
            that: isA<VerifyResetCodeRequest>().having(
              (VerifyResetCodeRequest r) => r.code,
              'code',
              '482910',
            ),
          ),
        ),
      ).thenAnswer((_) async => 'Reset code is valid.');

      final controller = AuthController(
        repository: repository,
        storage: storage,
        initialState: const AuthState(
          status: AuthStatus.unauthenticated,
          passwordResetEmail: 'ahmed@herafy.eg',
          otpResendSecondsRemaining: 45,
        ),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrapRtl(ResetPasswordScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('reset_stage_otp')), findsOneWidget);
      expect(find.byKey(const Key('reset_password_field')), findsNothing);

      // Invalid code stays on Stage 1 with error banner.
      await tester.enterText(find.byKey(const Key('otp_pinput')), '000000');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byKey(const Key('reset_stage_otp')), findsOneWidget);
      expect(find.byKey(const Key('reset_password_field')), findsNothing);
      expect(
        find.text('رمز التحقق غير صحيح أو منتهي الصلاحية'),
        findsOneWidget,
      );

      // Valid code unlocks Stage 2 with live PasswordStrengthIndicator.
      await tester.enterText(find.byKey(const Key('otp_pinput')), '482910');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reset_stage_password')), findsOneWidget);
      expect(find.byKey(const Key('reset_verified_code_chip')), findsOneWidget);
      expect(find.text('482910'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('reset_password_field')),
        'Herafy12',
      );
      await tester.pump();
      expect(find.byKey(const Key('password_strength_card')), findsOneWidget);
      expect(find.text('قوية'), findsOneWidget);

      // Tapping "تعديل الرمز" returns cleanly to Stage 1.
      await tester.tap(find.byKey(const Key('reset_change_code_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reset_stage_otp')), findsOneWidget);
      expect(find.byKey(const Key('reset_password_field')), findsNothing);
    },
  );
}
