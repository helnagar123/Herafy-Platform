import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/constants/api_endpoints.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/services/dio_api_client.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/auth_state.dart';
import 'package:flutter_application_1/features/auth/models/auth_user.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';
import 'package:flutter_application_1/features/auth/widgets/otp_code_input.dart';
import 'package:flutter_application_1/main.dart';

const bool _runLive = bool.fromEnvironment('RUN_LIVE_INTEGRATION');
const String _apiLogPath = String.fromEnvironment('API_LOG_PATH');

Future<String> _waitForOtpInLog(String email) async {
  if (_apiLogPath.isEmpty) {
    throw StateError(
      'API_LOG_PATH --dart-define is required for live OTP tests.',
    );
  }
  final escaped = RegExp.escape(email.toLowerCase());
  final pattern = RegExp('Email to $escaped \\|.*\\b(\\d{6})\\b');
  for (var attempt = 0; attempt < 20; attempt++) {
    final file = File(_apiLogPath);
    if (file.existsSync()) {
      final lines = file.readAsLinesSync();
      String? found;
      for (final line in lines) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          found = match.group(1);
        }
      }
      if (found != null) return found;
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
  throw StateError('OTP code for $email not found in $_apiLogPath');
}

AuthController _buildLiveController(
  InMemoryStorageService storage, {
  AuthState initialState = const AuthState(),
  int otpCooldownSeconds = 60,
}) {
  late final AuthController controller;
  final apiClient = DioApiClient(
    baseUrl: ApiEndpoints.baseUrl,
    tokenProvider: () async => controller.accessToken,
    onUnauthorized: () => controller.handleSessionExpired(),
  );
  final repository = RemoteAuthRepository(
    apiClient: apiClient,
    endpoints: AuthEndpointConfig.herafy,
  );
  controller = AuthController(
    repository: repository,
    storage: storage,
    initialState: initialState,
    otpCooldownSeconds: otpCooldownSeconds,
  );
  return controller;
}

Future<void> _waitUntil(bool Function() condition) async {
  for (var i = 0; i < 40; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
}

void main() {
  final runId = DateTime.now().millisecondsSinceEpoch % 100000000;
  final phoneSuffix = runId.toString().padLeft(8, '0');

  HttpOverrides? previousHttpOverrides;
  setUpAll(() {
    if (_runLive) {
      TestWidgetsFlutterBinding.ensureInitialized();
      previousHttpOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
    }
  });
  tearDownAll(() {
    if (_runLive) {
      HttpOverrides.global = previousHttpOverrides;
    }
  });

  group('Live Backend-to-Flutter Functional Integration (Herafy.API)', () {
    test('J1 + J4 + J5: Customer Register -> Confirm -> Login -> /me Restore -> Forgot/Reset -> Re-login -> Tampered 401', () async {
      final email = 'mob.cust.$runId@herafy-int.test';
      final phone = '010$phoneSuffix';
      const initialPass = 'HerafyMob1';
      const updatedPass = 'HerafyMob2';

      final storage = InMemoryStorageService();
      final controller = _buildLiveController(storage);
      addTearDown(controller.dispose);

      // 1. Register Customer (real POST /api/auth/register).
      final regOk = await controller.register(
        fullName: 'أحمد حسن',
        email: email,
        phoneNumber: phone,
        password: initialPass,
        role: UserRole.client,
      );
      expect(regOk, isTrue);
      expect(controller.state.hasPendingOtp, isTrue);

      // 2. Confirm Email with real 6-digit OTP (POST /api/auth/confirm-email).
      final confirmOtp = await _waitForOtpInLog(email);
      final confirmOk = await controller.verifyEmailOtp(confirmOtp);
      expect(confirmOk, isTrue);
      expect(controller.state.infoMessage, isNotNull);
      expect(controller.state.prefilledEmail, email);

      // 3. Login with real credentials (POST /api/auth/login).
      final loginOk = await controller.login(
        email: email,
        password: initialPass,
      );
      expect(loginOk, isTrue);
      expect(controller.state.isAuthenticated, isTrue);
      expect(controller.state.currentRole, UserRole.client);
      expect(controller.state.session?.user.fullName, 'أحمد حسن');
      expect(controller.state.session?.user.email, email);

      // 4. Cold-boot Session Restore validated live via GET /api/auth/me.
      final restoredController = _buildLiveController(storage);
      addTearDown(restoredController.dispose);
      await restoredController.restoreSession();
      expect(restoredController.state.isAuthenticated, isTrue);
      expect(restoredController.state.session?.user.email, email);
      expect(restoredController.state.session?.user.role, UserRole.client);

      // 5. Logout clears storage.
      await restoredController.logout();
      expect(restoredController.state.isAuthenticated, isFalse);
      expect(
        await storage.readString(AppConstants.authSessionStorageKey),
        isNull,
      );

      // 6. Forgot Password -> Verify Reset Code (wrong 400 / valid 200) ->
      //    Weak Password 400 (OTP NOT burned - BE-OBS-01 fixed!) ->
      //    Valid Reset Password with SAME code -> Reuse rejected -> Old fails / New succeeds.
      final forgotOk = await restoredController.requestPasswordReset(email);
      expect(forgotOk, isTrue);
      expect(restoredController.state.canResetPassword, isTrue);
      expect(restoredController.state.hasVerifiedResetCode, isFalse);

      final resetOtp = await _waitForOtpInLog(email);
      final wrongCode = resetOtp == '000000' ? '111111' : '000000';

      final wrongVerifyOk = await restoredController.verifyResetCode(wrongCode);
      expect(wrongVerifyOk, isFalse);
      expect(restoredController.state.failure?.kind, AuthErrorKind.otpInvalid);
      expect(restoredController.state.hasVerifiedResetCode, isFalse);

      final validVerifyOk = await restoredController.verifyResetCode(resetOtp);
      expect(validVerifyOk, isTrue);
      expect(restoredController.state.hasVerifiedResetCode, isTrue);
      expect(restoredController.state.verifiedResetCode, resetOtp);

      // Weak password fails Identity validation WITHOUT consuming the valid OTP.
      final weakResetOk = await restoredController.resetPassword(
        newPassword: 'alllower1',
        confirmPassword: 'alllower1',
      );
      expect(weakResetOk, isFalse);
      expect(restoredController.state.hasVerifiedResetCode, isTrue);

      // Retrying with a strong password using the SAME verified OTP succeeds.
      final resetOk = await restoredController.resetPassword(
        newPassword: updatedPass,
        confirmPassword: updatedPass,
      );
      expect(resetOk, isTrue);
      expect(restoredController.state.passwordResetCompleted, isTrue);
      expect(restoredController.state.hasVerifiedResetCode, isFalse);

      // Old password rejected with 401.
      final oldLoginOk = await restoredController.login(
        email: email,
        password: initialPass,
      );
      expect(oldLoginOk, isFalse);
      expect(
        restoredController.state.failure?.kind,
        AuthErrorKind.invalidCredentials,
      );

      // New password accepted with 200.
      final newLoginOk = await restoredController.login(
        email: email,
        password: updatedPass,
      );
      expect(newLoginOk, isTrue);
      expect(restoredController.state.isAuthenticated, isTrue);

      // 7. Tampered JWT rejected by real GET /api/auth/me -> sessionExpired.
      final tamperedStorage = InMemoryStorageService();
      await tamperedStorage.writeString(
        AppConstants.authSessionStorageKey,
        jsonEncode(
          AuthSession(
            accessToken: 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.invalid',
            expiresAt: DateTime.utc(2099, 1, 1),
            user: AuthUser(id: 'x', email: email, role: UserRole.client),
          ).toJson(),
        ),
      );
      final tamperedController = _buildLiveController(tamperedStorage);
      addTearDown(tamperedController.dispose);
      await tamperedController.restoreSession();
      expect(tamperedController.state.status, AuthStatus.unauthenticated);
      expect(
        tamperedController.state.failure?.kind,
        AuthErrorKind.sessionExpired,
      );
      expect(
        await tamperedStorage.readString(AppConstants.authSessionStorageKey),
        isNull,
      );
    });

    test('J2 + J3: Craftsman Register -> 401 Unconfirmed Login Recovery -> 429 Cooldown Sync -> Confirm -> 409 Conflict -> Login', () async {
      final email = 'mob.craft.$runId@herafy-int.test';
      final phone = '011$phoneSuffix';
      const pass = 'CraftPass1';

      final storage = InMemoryStorageService();
      final controller = _buildLiveController(storage);
      addTearDown(controller.dispose);

      // Register Craftsman.
      expect(
        await controller.register(
          fullName: 'محمد علي',
          email: email,
          phoneNumber: phone,
          password: pass,
          role: UserRole.serviceProvider,
        ),
        isTrue,
      );
      final otp = await _waitForOtpInLog(email);
      controller.cancelPendingOtp();

      // Attempt Login before confirming email -> 401 emailNotVerified.
      expect(await controller.login(email: email, password: pass), isFalse);
      expect(controller.state.failure?.kind, AuthErrorKind.emailNotVerified);
      expect(controller.state.failure?.emailForAction, email);

      // Recovery CTA hits 429 cooldown -> opens OTP step synced to Retry-After.
      expect(await controller.initiateEmailVerification(email), isTrue);
      expect(controller.state.hasPendingOtp, isTrue);
      expect(controller.state.otpResendSecondsRemaining, greaterThan(0));

      // Confirm email succeeds.
      expect(await controller.verifyEmailOtp(otp), isTrue);

      // Duplicate email registration hits 409 Conflict.
      expect(
        await controller.register(
          fullName: 'مكرر',
          email: email,
          phoneNumber: '012$phoneSuffix',
          password: pass,
          role: UserRole.serviceProvider,
        ),
        isFalse,
      );
      expect(controller.state.failure?.kind, AuthErrorKind.conflict);

      // Login as Craftsman -> UserRole.serviceProvider.
      expect(await controller.login(email: email, password: pass), isTrue);
      expect(controller.state.currentRole, UserRole.serviceProvider);
      expect(controller.state.session?.user.fullName, 'محمد علي');
    });

    testWidgets(
      'Real MyApp UI + GoRouter End-to-End Flow Against Live Herafy.API (Register -> Pinput OTP -> Login -> ClientShell -> Logout)',
      (WidgetTester tester) async {
        final email = 'mob.ui.$runId@herafy-int.test';
        final phone = '015$phoneSuffix';
        const pass = 'UiFlowPass1';

        final storage = InMemoryStorageService();
        final controller = _buildLiveController(
          storage,
          initialState: const AuthState(status: AuthStatus.unauthenticated),
          otpCooldownSeconds: 0,
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MyApp(
            authController: controller,
            storageService: storage,
            initialLocation: AppRoutes.login,
          ),
        );
        await tester.pumpAndSettle();

        // Navigate to RegisterScreen.
        await tester.ensureVisible(find.byKey(const Key('login_register_btn')));
        await tester.tap(find.byKey(const Key('login_register_btn')));
        await tester.pumpAndSettle();

        // Fill Register form and submit to live Backend.
        await tester.enterText(
          find.byKey(const Key('register_fullname_field')),
          'سارة محمود',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          email,
        );
        await tester.enterText(
          find.byKey(const Key('register_phone_field')),
          phone,
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          pass,
        );
        await tester.enterText(
          find.byKey(const Key('register_confirm_password_field')),
          pass,
        );
        await tester.ensureVisible(
          find.byKey(const Key('register_submit_btn')),
        );
        final registerBtn = tester.widget<PrimaryButton>(
          find.byKey(const Key('register_submit_btn')),
        );
        final otp = await tester.runAsync(() async {
          registerBtn.onPressed?.call();
          await _waitUntil(() => controller.state.hasPendingOtp);
          return _waitForOtpInLog(email);
        });
        await tester.pumpAndSettle();

        // Landed on OtpVerificationScreen showing live target email.
        // Pasting 6-digit OTP auto-submits without tapping otp_submit_btn.
        expect(find.text(email), findsOneWidget);
        final otpState = tester.state<OtpCodeInputState>(
          find.byType(OtpCodeInput),
        );
        await tester.runAsync(() async {
          otpState.applyPastedText(otp!);
          await _waitUntil(() => controller.state.infoMessage != null);
        });
        await tester.pumpAndSettle();

        // Returned to LoginScreen with green confirmation banner & prefilled email.
        expect(find.byKey(const Key('login_info_banner')), findsOneWidget);

        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          pass,
        );
        final loginBtn = tester.widget<PrimaryButton>(
          find.byKey(const Key('login_submit_btn')),
        );
        await tester.runAsync(() async {
          loginBtn.onPressed?.call();
          await _waitUntil(() => controller.state.isAuthenticated);
        });
        await tester.pumpAndSettle();

        // Authenticated -> ClientShellScreen displays live Backend fullName & email.
        expect(find.byKey(const Key('client_shell_scaffold')), findsOneWidget);
        await tester.tap(find.byKey(const Key('shell_tab_4')));
        await tester.pumpAndSettle();
        expect(find.text('سارة محمود'), findsOneWidget);
        expect(find.text(email), findsOneWidget);

        // Logout returns cleanly to LoginScreen.
        await tester.tap(find.byKey(const Key('shell_logout_btn')));
        await tester.pumpAndSettle();
        expect(find.text('تسجيل الدخول إلى حرفي'), findsOneWidget);
      },
    );
  }, skip: !_runLive);
}
