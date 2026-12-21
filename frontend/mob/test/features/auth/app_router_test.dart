import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/app/app_router.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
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
    user: AuthUser(id: 'c-1', phone: '01019482731', role: UserRole.client),
  );
  const providerSession = AuthSession(
    accessToken: 'tok-provider',
    user: AuthUser(
      id: 'p-1',
      phone: '01024859120',
      role: UserRole.serviceProvider,
    ),
  );
  const adminSession = AuthSession(
    accessToken: 'tok-admin',
    user: AuthUser(
      id: 'a-1',
      phone: '01000000001',
      role: UserRole.administrator,
    ),
  );

  setUpAll(() {
    registerFallbackValue(
      const LoginRequest(phone: '01019482731', password: 'Password1'),
    );
    registerFallbackValue(
      const RegisterRequest(
        role: UserRole.serviceProvider,
        phone: '01024859120',
        password: 'Password1',
      ),
    );
    registerFallbackValue(
      const OtpVerifyRequest(
        phone: '01024859120',
        code: '482910',
        purpose: OtpPurpose.registration,
      ),
    );
    registerFallbackValue(const ForgotPasswordRequest(phone: '01019482731'));
    registerFallbackValue(
      const ResetPasswordRequest(
        phone: '01019482731',
        resetToken: 'tok',
        newPassword: 'NewPassword1',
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

    test(
      'isolates authenticated Client, Provider, and Admin to their own routes',
      () {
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
      },
    );
  });

  group('End-to-end GoRouter journeys', () {
    late _MockAuthRepository repository;
    late InMemoryStorageService storage;

    setUp(() {
      repository = _MockAuthRepository();
      storage = InMemoryStorageService();
      when(() => repository.logout(refreshToken: any(named: 'refreshToken')))
          .thenAnswer((_) async {});
    });

    testWidgets(
      'Protected route redirects guest to Login, then Login -> Client Shell -> Logout',
      (WidgetTester tester) async {
        when(() => repository.login(any())).thenAnswer(
          (_) async => const AuthOperationResult(session: clientSession),
        );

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

        // Redirected to Login.
        expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);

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

        // Landed on Client shell with 5 tabs.
        expect(find.byKey(const Key('client_shell_scaffold')), findsOneWidget);
        expect(find.text('الخدمات'), findsOneWidget);
        expect(find.text('حاسبة التكلفة'), findsOneWidget);

        // Switch to Account tab and logout.
        await tester.tap(find.byKey(const Key('shell_tab_4')));
        await tester.pumpAndSettle();
        expect(find.text('01019482731'), findsOneWidget);

        await tester.tap(find.byKey(const Key('shell_logout_btn')));
        await tester.pumpAndSettle();
        expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);
      },
    );

    testWidgets(
      'Administrator login routes to AdminUnsupportedScreen and logs out cleanly',
      (WidgetTester tester) async {
        when(() => repository.login(any())).thenAnswer(
          (_) async => const AuthOperationResult(session: adminSession),
        );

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
          find.byKey(const Key('login_phone_field')),
          '01000000001',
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
      'Registration (Provider) -> OTP Verification -> Provider Shell',
      (WidgetTester tester) async {
        when(
          () => repository.register(any()),
        ).thenAnswer((_) async => const AuthOperationResult(requiresOtp: true));
        when(() => repository.verifyOtp(any())).thenAnswer(
          (_) async => const AuthOperationResult(session: providerSession),
        );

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
          find.byKey(const Key('register_phone_field')),
          '01024859120',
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

        expect(find.text('تأكيد رقم الهاتف (SMS)'), findsOneWidget);
        expect(find.text('01024859120'), findsOneWidget);

        await tester.enterText(find.byKey(const Key('otp_pinput')), '482910');
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('otp_submit_btn')));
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
      'Forgot Password -> OTP -> Reset Password -> Success -> Login',
      (WidgetTester tester) async {
        when(() => repository.requestPasswordReset(any()))
            .thenAnswer((_) async {});
        when(() => repository.verifyOtp(any())).thenAnswer(
          (_) async => const AuthOperationResult(resetToken: 'reset-ok'),
        );
        when(() => repository.resetPassword(any())).thenAnswer((_) async {});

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
          find.byKey(const Key('forgot_phone_field')),
          '01019482731',
        );
        await tester.tap(find.byKey(const Key('forgot_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.text('تأكيد رقم الهاتف (SMS)'), findsOneWidget);
        await tester.enterText(find.byKey(const Key('otp_pinput')), '112233');
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('otp_submit_btn')));
        await tester.pumpAndSettle();

        expect(find.text('تعيين كلمة مرور جديدة'), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('reset_password_field')),
          'Herafy2026',
        );
        await tester.enterText(
          find.byKey(const Key('reset_confirm_password_field')),
          'Herafy2026',
        );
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
