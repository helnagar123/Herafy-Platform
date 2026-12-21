import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/app/app_router.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/auth_state.dart';
import 'package:flutter_application_1/features/auth/models/auth_user.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';
import 'package:flutter_application_1/main.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  const clientSession = AuthSession(
    accessToken: 'tok-client',
    user: AuthUser(
      id: 'c-1',
      email: 'ahmed@herafy.eg',
      fullName: 'أحمد حسن',
      role: UserRole.client,
    ),
  );
  const providerSession = AuthSession(
    accessToken: 'tok-provider',
    user: AuthUser(
      id: 'p-1',
      email: 'mohamed@herafy.eg',
      fullName: 'محمد علي',
      role: UserRole.serviceProvider,
    ),
  );
  const adminSession = AuthSession(
    accessToken: 'tok-admin',
    user: AuthUser(
      id: 'a-1',
      email: 'admin@herafy.eg',
      fullName: 'مدير النظام',
      role: UserRole.administrator,
    ),
  );

  setUpAll(() {
    registerFallbackValue(
      const LoginRequest(email: 'ahmed@herafy.eg', password: 'Password1'),
    );
    registerFallbackValue(
      const RegisterRequest(
        fullName: 'محمد علي',
        email: 'mohamed@herafy.eg',
        phoneNumber: '01112345678',
        password: 'Password1',
        role: UserRole.serviceProvider,
      ),
    );
    registerFallbackValue(
      const ConfirmEmailRequest(email: 'mohamed@herafy.eg', code: '482910'),
    );
    registerFallbackValue(
      const ForgotPasswordRequest(email: 'ahmed@herafy.eg'),
    );
    registerFallbackValue(
      const VerifyResetCodeRequest(email: 'ahmed@herafy.eg', code: '112233'),
    );
    registerFallbackValue(
      const ResetPasswordRequest(
        email: 'ahmed@herafy.eg',
        code: '112233',
        newPassword: 'NewPassword1',
        confirmPassword: 'NewPassword1',
      ),
    );
  });

  group('AppRouter.computeRedirect guard matrix', () {
    test('routes initial/restoring states strictly to splash', () {
      expect(
        AppRouter.computeRedirect(
          authState: const AuthState(status: AuthStatus.initial),
          location: AppRoutes.clientHome,
        ),
        AppRoutes.splash,
      );
      expect(
        AppRouter.computeRedirect(
          authState: const AuthState(status: AuthStatus.restoring),
          location: AppRoutes.splash,
        ),
        isNull,
      );
    });

    test(
      'blocks unauthenticated access to protected and incomplete flow routes',
      () {
        const guest = AuthState(status: AuthStatus.unauthenticated);
        expect(
          AppRouter.computeRedirect(
            authState: guest,
            location: AppRoutes.clientHome,
          ),
          AppRoutes.login,
        );
        expect(
          AppRouter.computeRedirect(
            authState: guest,
            location: AppRoutes.providerHome,
          ),
          AppRoutes.login,
        );
        expect(
          AppRouter.computeRedirect(
            authState: guest,
            location: AppRoutes.adminUnsupported,
          ),
          AppRoutes.login,
        );
        expect(
          AppRouter.computeRedirect(
            authState: guest,
            location: AppRoutes.otpVerification,
          ),
          AppRoutes.login,
        );
        expect(
          AppRouter.computeRedirect(
            authState: guest,
            location: AppRoutes.resetPassword,
          ),
          AppRoutes.login,
        );
        expect(
          AppRouter.computeRedirect(
            authState: guest,
            location: AppRoutes.login,
          ),
          isNull,
        );
        expect(
          AppRouter.computeRedirect(
            authState: guest,
            location: AppRoutes.register,
          ),
          isNull,
        );
        expect(
          AppRouter.computeRedirect(
            authState: guest,
            location: AppRoutes.forgotPassword,
          ),
          isNull,
        );
      },
    );

    test('isolates authenticated Customer, Craftsman, and Admin to their own routes', () {
      const clientState = AuthState(
        status: AuthStatus.authenticated,
        session: clientSession,
      );
      expect(
        AppRouter.computeRedirect(
          authState: clientState,
          location: AppRoutes.login,
        ),
        AppRoutes.clientHome,
      );
      expect(
        AppRouter.computeRedirect(
          authState: clientState,
          location: AppRoutes.providerHome,
        ),
        AppRoutes.clientHome,
      );
      expect(
        AppRouter.computeRedirect(
          authState: clientState,
          location: AppRoutes.clientHome,
        ),
        isNull,
      );

      const providerState = AuthState(
        status: AuthStatus.authenticated,
        session: providerSession,
      );
      expect(
        AppRouter.computeRedirect(
          authState: providerState,
          location: AppRoutes.clientHome,
        ),
        AppRoutes.providerHome,
      );

      const adminState = AuthState(
        status: AuthStatus.authenticated,
        session: adminSession,
      );
      expect(
        AppRouter.computeRedirect(
          authState: adminState,
          location: AppRoutes.clientHome,
        ),
        AppRoutes.adminUnsupported,
      );
      expect(
        AppRouter.computeRedirect(
          authState: adminState,
          location: AppRoutes.providerHome,
        ),
        AppRoutes.adminUnsupported,
      );
    });
  });

  group('End-to-end GoRouter journeys', () {
    late _MockAuthRepository repository;
    late InMemoryStorageService storage;

    setUp(() {
      repository = _MockAuthRepository();
      storage = InMemoryStorageService();
    });

    testWidgets(
      'Protected route redirects guest to Login, then Login -> Client Shell -> Logout',
      (WidgetTester tester) async {
        when(() => repository.login(any()))
            .thenAnswer((_) async => clientSession);

        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MyApp(
            authController: controller,
            initialLocation: AppRoutes.clientHome,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);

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

        expect(find.byKey(const Key('client_shell_scaffold')), findsOneWidget);
        expect(find.text('الخدمات'), findsOneWidget);
        expect(find.text('حاسبة التكلفة'), findsOneWidget);

        await tester.tap(find.byKey(const Key('shell_tab_4')));
        await tester.pumpAndSettle();
        expect(find.text('أحمد حسن'), findsOneWidget);
        expect(find.text('ahmed@herafy.eg'), findsOneWidget);

        await tester.tap(find.byKey(const Key('shell_logout_btn')));
        await tester.pumpAndSettle();
        expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);
      },
    );

    testWidgets(
      'Administrator login routes to AdminUnsupportedScreen and logs out cleanly',
      (WidgetTester tester) async {
        when(() => repository.login(any()))
            .thenAnswer((_) async => adminSession);

        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MyApp(authController: controller, initialLocation: AppRoutes.login),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'admin@herafy.eg',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'AdminPass1',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.text('لوحة الإدارة متاحة على الويب فقط'), findsOneWidget);

        await tester.tap(find.byKey(const Key('admin_logout_btn')));
        await tester.pumpAndSettle();
        expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);
      },
    );

    testWidgets(
      'Registration (Craftsman) -> Email Confirmation -> Login Banner -> Provider Shell',
      (WidgetTester tester) async {
        when(() => repository.register(any())).thenAnswer(
          (_) async => const RegisterResponse(
            message: 'Registration successful.',
            email: 'mohamed@herafy.eg',
          ),
        );
        when(() => repository.confirmEmail(any()))
            .thenAnswer((_) async => 'Email confirmed successfully.');
        when(() => repository.login(any()))
            .thenAnswer((_) async => providerSession);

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

        await tester.ensureVisible(find.byKey(const Key('login_register_btn')));
        await tester.tap(find.byKey(const Key('login_register_btn')));
        await tester.pumpAndSettle();

        expect(find.text('إنشاء حساب جديد'), findsOneWidget);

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
          'Provider123',
        );
        await tester.enterText(
          find.byKey(const Key('register_confirm_password_field')),
          'Provider123',
        );

        await tester.ensureVisible(
          find.byKey(const Key('register_submit_btn')),
        );
        await tester.tap(find.byKey(const Key('register_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.text('تأكيد البريد الإلكتروني'), findsWidgets);
        expect(find.text('mohamed@herafy.eg'), findsOneWidget);

        // Typing/pasting 6th digit auto-submits without tapping otp_submit_btn.
        await tester.enterText(find.byKey(const Key('otp_pinput')), '482910');
        await tester.pumpAndSettle();

        // Confirm email returns to Login with green success banner & prefilled email.
        expect(find.byKey(const Key('login_info_banner')), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'Provider123',
        );
        await tester.tap(find.byKey(const Key('login_submit_btn')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('provider_shell_scaffold')),
          findsOneWidget,
        );
        expect(find.text('عروض الأسعار'), findsOneWidget);
        expect(find.text('أعمالي'), findsOneWidget);
      },
    );

    testWidgets(
      'Forgot Password -> Verify Reset Code (blocks invalid, unlocks Stage 2 on 200) -> Reset Password -> Success -> Login',
      (WidgetTester tester) async {
        when(() => repository.requestPasswordReset(any()))
            .thenAnswer((_) async => 'Received');
        when(
          () => repository.verifyResetCode(
            any(
              that: isA<VerifyResetCodeRequest>().having(
                (VerifyResetCodeRequest r) => r.code,
                'code',
                '999999',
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
                '112233',
              ),
            ),
          ),
        ).thenAnswer((_) async => 'Reset code is valid.');
        when(() => repository.resetPassword(any()))
            .thenAnswer((_) async => 'Password has been reset successfully.');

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

        await tester.tap(find.byKey(const Key('login_forgot_password_btn')));
        await tester.pumpAndSettle();
        expect(find.text('استعادة كلمة المرور'), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('forgot_email_field')),
          'ahmed@herafy.eg',
        );
        await tester.tap(find.byKey(const Key('forgot_submit_btn')));
        await tester.pumpAndSettle();

        // Lands on Stage 1 (OTP only): password inputs are NOT visible yet.
        expect(find.text('تأكيد رمز الاستعادة'), findsOneWidget);
        expect(find.byKey(const Key('reset_stage_otp')), findsOneWidget);
        expect(find.byKey(const Key('otp_pinput')), findsOneWidget);
        expect(find.byKey(const Key('reset_password_field')), findsNothing);

        // Wrong 6-digit code hits Backend and stays blocked on Stage 1.
        await tester.enterText(find.byKey(const Key('otp_pinput')), '999999');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byKey(const Key('reset_stage_otp')), findsOneWidget);
        expect(find.byKey(const Key('reset_password_field')), findsNothing);
        expect(
          find.text('رمز التحقق غير صحيح أو منتهي الصلاحية'),
          findsOneWidget,
        );

        // Valid 6-digit code verifies with Backend and unlocks Stage 2.
        await tester.enterText(find.byKey(const Key('otp_pinput')), '112233');
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('reset_stage_password')), findsOneWidget);
        expect(find.text('تعيين كلمة مرور جديدة'), findsOneWidget);
        expect(find.byKey(const Key('reset_password_field')), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('reset_password_field')),
          'Herafy2026',
        );
        await tester.enterText(
          find.byKey(const Key('reset_confirm_password_field')),
          'Herafy2026',
        );
        await tester.ensureVisible(find.byKey(const Key('reset_submit_btn')));
        await tester.tap(find.byKey(const Key('reset_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.text('تم تغيير كلمة المرور بنجاح'), findsOneWidget);

        await tester.tap(find.byKey(const Key('reset_success_login_btn')));
        await tester.pumpAndSettle();
        expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);
      },
    );

    testWidgets(
      '401 session expiry redirects from ClientShell to Login with banner',
      (WidgetTester tester) async {
        final controller = AuthController(
          repository: repository,
          storage: storage,
          initialState: const AuthState(
            status: AuthStatus.authenticated,
            session: clientSession,
          ),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MyApp(
            authController: controller,
            initialLocation: AppRoutes.clientHome,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('client_shell_scaffold')), findsOneWidget);

        await controller.handleSessionExpired();
        await tester.pumpAndSettle();

        expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);
        expect(find.text('انتهت جلسة العمل'), findsOneWidget);
      },
    );
  });
}
