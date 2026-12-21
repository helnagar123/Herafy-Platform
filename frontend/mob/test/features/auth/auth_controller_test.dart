import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/auth_state.dart';
import 'package:flutter_application_1/features/auth/models/auth_user.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  const clientSession = AuthSession(
    accessToken: 'jwt-client-123',
    refreshToken: 'ref-client-456',
    user: AuthUser(id: 'client-1', phone: '01019482731', role: UserRole.client),
  );

  setUpAll(() {
    registerFallbackValue(
      const LoginRequest(phone: '01019482731', password: 'Password1'),
    );
    registerFallbackValue(
      const RegisterRequest(
        role: UserRole.client,
        phone: '01019482731',
        password: 'Password1',
      ),
    );
    registerFallbackValue(
      const OtpVerifyRequest(
        phone: '01019482731',
        code: '123456',
        purpose: OtpPurpose.registration,
      ),
    );
    registerFallbackValue(
      const ResendOtpRequest(
        phone: '01019482731',
        purpose: OtpPurpose.registration,
      ),
    );
    registerFallbackValue(const ForgotPasswordRequest(phone: '01019482731'));
    registerFallbackValue(
      const ResetPasswordRequest(
        phone: '01019482731',
        resetToken: 'reset-tok',
        newPassword: 'Password2',
      ),
    );
  });

  late _MockAuthRepository repository;
  late InMemoryStorageService storage;
  late AuthController controller;

  setUp(() {
    repository = _MockAuthRepository();
    storage = InMemoryStorageService();
    controller = AuthController(
      repository: repository,
      storage: storage,
      otpCooldownSeconds: 2,
      timerTick: const Duration(milliseconds: 20),
    );
  });

  tearDown(() {
    controller.dispose();
  });

  group('Session restoration', () {
    test('transitions to unauthenticated when storage is empty', () async {
      await controller.restoreSession();
      expect(controller.state.status, AuthStatus.unauthenticated);
      expect(controller.state.session, isNull);
    });

    test('restores persisted session into authenticated state', () async {
      await storage.writeString(
        AppConstants.authSessionStorageKey,
        jsonEncode(clientSession.toJson()),
      );

      await controller.restoreSession();

      expect(controller.state.status, AuthStatus.authenticated);
      expect(controller.state.session, clientSession);
      expect(controller.accessToken, 'jwt-client-123');
    });

    test('clears corrupt stored payload and becomes unauthenticated', () async {
      await storage.writeString(
        AppConstants.authSessionStorageKey,
        '{corrupt-json',
      );

      await controller.restoreSession();

      expect(controller.state.status, AuthStatus.unauthenticated);
      expect(
        await storage.readString(AppConstants.authSessionStorageKey),
        isNull,
      );
    });
  });

  group('Login & duplicate submission protection', () {
    test(
      'authenticates, normalizes Arabic digits, and persists session',
      () async {
        when(() => repository.login(any())).thenAnswer(
          (_) async => const AuthOperationResult(session: clientSession),
        );

        final ok = await controller.login(
          phone: '٠١٠١٩٤٨٢٧٣١',
          password: 'Password1',
        );

        expect(ok, isTrue);
        expect(controller.state.isAuthenticated, isTrue);
        expect(controller.state.session, clientSession);
        expect(
          await storage.readString(AppConstants.authSessionStorageKey),
          isNotNull,
        );

        final captured =
            verify(() => repository.login(captureAny())).captured.single
                as LoginRequest;
        expect(captured.phone, '01019482731');
      },
    );

    test(
      'blocks duplicate concurrent login submissions while loading',
      () async {
        final completer = Completer<AuthOperationResult>();
        when(() => repository.login(any())).thenAnswer((_) => completer.future);

        final firstCall = controller.login(
          phone: '01019482731',
          password: 'Password1',
        );
        expect(controller.state.isLoading, isTrue);

        final secondResult = await controller.login(
          phone: '01019482731',
          password: 'Password1',
        );
        expect(secondResult, isFalse);

        completer.complete(const AuthOperationResult(session: clientSession));
        expect(await firstCall, isTrue);
        verify(() => repository.login(any())).called(1);
      },
    );

    test(
      'maps phoneNotVerified failure with phoneForAction for recovery',
      () async {
        when(() => repository.login(any())).thenThrow(
          const ApiException(
            'Phone not verified',
            statusCode: 403,
            type: ApiErrorType.forbidden,
            errorCode: 'PHONE_NOT_VERIFIED',
          ),
        );

        final ok = await controller.login(
          phone: '01019482731',
          password: 'Password1',
        );

        expect(ok, isFalse);
        expect(controller.state.failure?.kind, AuthErrorKind.phoneNotVerified);
        expect(controller.state.failure?.phoneForAction, '01019482731');
      },
    );
  });

  group('Registration, OTP verification & resend countdown', () {
    test('rejects Administrator registration on mobile', () async {
      final ok = await controller.register(
        role: UserRole.administrator,
        phone: '01019482731',
        password: 'Password1',
      );

      expect(ok, isFalse);
      expect(controller.state.failure, isNotNull);
      verifyZeroInteractions(repository);
    });

    test(
      'registers Provider, counts down OTP timer, resends at 0, and verifies',
      () async {
        when(
          () => repository.register(any()),
        ).thenAnswer((_) async => const AuthOperationResult(requiresOtp: true));
        when(() => repository.resendOtp(any())).thenAnswer((_) async {});
        const providerSession = AuthSession(
          accessToken: 'jwt-prov',
          user: AuthUser(
            id: 'prov-1',
            phone: '01024859120',
            role: UserRole.serviceProvider,
          ),
        );
        when(() => repository.verifyOtp(any())).thenAnswer(
          (_) async => const AuthOperationResult(session: providerSession),
        );

        final registered = await controller.register(
          role: UserRole.serviceProvider,
          phone: '01024859120',
          password: 'Password1',
        );

        expect(registered, isTrue);
        expect(controller.state.hasPendingOtp, isTrue);
        expect(controller.state.otpResendSecondsRemaining, 2);

        // Resend blocked while cooldown > 0.
        expect(await controller.resendOtp(), isFalse);
        verifyNever(() => repository.resendOtp(any()));

        // Wait for countdown to reach 0.
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(controller.state.otpResendSecondsRemaining, 0);

        // Resend succeeds and resets cooldown.
        expect(await controller.resendOtp(), isTrue);
        expect(controller.state.otpResendSecondsRemaining, 2);
        verify(() => repository.resendOtp(any())).called(1);

        // Verify OTP completes authentication.
        final verified = await controller.verifyOtp('٤٨٢٩١٠');
        expect(verified, isTrue);
        expect(controller.state.isAuthenticated, isTrue);
        expect(controller.state.currentRole, UserRole.serviceProvider);
        expect(controller.state.hasPendingOtp, isFalse);
      },
    );
  });

  group('Forgot Password -> OTP -> Reset Password flow', () {
    test('completes full password reset lifecycle', () async {
      when(() => repository.requestPasswordReset(any()))
          .thenAnswer((_) async {});
      when(() => repository.verifyOtp(any())).thenAnswer(
        (_) async => const AuthOperationResult(resetToken: 'reset-tok-99'),
      );
      when(() => repository.resetPassword(any())).thenAnswer((_) async {});

      expect(await controller.requestPasswordReset('01019482731'), isTrue);
      expect(
        controller.state.pendingVerification?.purpose,
        OtpPurpose.passwordReset,
      );

      expect(await controller.verifyOtp('482910'), isTrue);
      expect(controller.state.canResetPassword, isTrue);
      expect(controller.state.passwordResetToken, 'reset-tok-99');

      expect(await controller.resetPassword('NewPass123'), isTrue);
      expect(controller.state.passwordResetCompleted, isTrue);
      expect(controller.state.canResetPassword, isFalse);

      controller.acknowledgePasswordResetSuccess();
      expect(controller.state.passwordResetCompleted, isFalse);
    });
  });

  group('Logout & 401 session expiry', () {
    test('logout clears storage even when remote call fails offline', () async {
      when(() => repository.login(any())).thenAnswer(
        (_) async => const AuthOperationResult(session: clientSession),
      );
      when(() => repository.logout(refreshToken: any(named: 'refreshToken')))
          .thenThrow(const ApiException('offline', type: ApiErrorType.network));

      await controller.login(phone: '01019482731', password: 'Password1');
      expect(controller.state.isAuthenticated, isTrue);

      await controller.logout();

      expect(controller.state.status, AuthStatus.unauthenticated);
      expect(controller.state.session, isNull);
      expect(
        await storage.readString(AppConstants.authSessionStorageKey),
        isNull,
      );
    });

    test(
      'handleSessionExpired clears storage and exposes sessionExpired banner',
      () async {
        when(() => repository.login(any())).thenAnswer(
          (_) async => const AuthOperationResult(session: clientSession),
        );

        await controller.login(phone: '01019482731', password: 'Password1');
        await controller.handleSessionExpired();

        expect(controller.state.status, AuthStatus.unauthenticated);
        expect(controller.state.failure?.kind, AuthErrorKind.sessionExpired);
        expect(
          await storage.readString(AppConstants.authSessionStorageKey),
          isNull,
        );
      },
    );
  });
}
