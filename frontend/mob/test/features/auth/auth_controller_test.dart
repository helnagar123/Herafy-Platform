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
  final clientSession = AuthSession(
    accessToken: 'jwt-client-123',
    expiresAt: DateTime.utc(2099, 1, 1),
    user: const AuthUser(
      id: 'client-1',
      email: 'ahmed@herafy.eg',
      fullName: 'أحمد حسن',
      role: UserRole.client,
    ),
  );

  setUpAll(() {
    registerFallbackValue(
      const LoginRequest(email: 'ahmed@herafy.eg', password: 'Password1'),
    );
    registerFallbackValue(
      const RegisterRequest(
        fullName: 'أحمد حسن',
        email: 'ahmed@herafy.eg',
        phoneNumber: '01019482731',
        password: 'Password1',
        role: UserRole.client,
      ),
    );
    registerFallbackValue(
      const ConfirmEmailRequest(email: 'ahmed@herafy.eg', code: '123456'),
    );
    registerFallbackValue(
      const ResendConfirmationRequest(email: 'ahmed@herafy.eg'),
    );
    registerFallbackValue(
      const ForgotPasswordRequest(email: 'ahmed@herafy.eg'),
    );
    registerFallbackValue(
      const VerifyResetCodeRequest(email: 'ahmed@herafy.eg', code: '123456'),
    );
    registerFallbackValue(
      const ResetPasswordRequest(
        email: 'ahmed@herafy.eg',
        code: '123456',
        newPassword: 'NewPassword1',
        confirmPassword: 'NewPassword1',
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

  group('Session restoration with GET /api/auth/me', () {
    test('transitions to unauthenticated when storage is empty', () async {
      await controller.restoreSession();
      expect(controller.state.status, AuthStatus.unauthenticated);
      expect(controller.state.session, isNull);
    });

    test('validates stored JWT via /api/auth/me and refreshes user', () async {
      await storage.writeString(
        AppConstants.authSessionStorageKey,
        jsonEncode(clientSession.toJson()),
      );
      const refreshedUser = AuthUser(
        id: 'client-1',
        email: 'ahmed@herafy.eg',
        fullName: 'أحمد حسن المحدّث',
        role: UserRole.client,
      );
      when(() => repository.getCurrentUser()).thenAnswer((_) async {
        // Verify Bearer token is exposed during restore call.
        expect(controller.accessToken, 'jwt-client-123');
        return refreshedUser;
      });

      await controller.restoreSession();

      expect(controller.state.status, AuthStatus.authenticated);
      expect(controller.state.session?.user, refreshedUser);
      expect(controller.accessToken, 'jwt-client-123');
    });

    test(
      'clears storage and emits sessionExpired when /me returns 401',
      () async {
        await storage.writeString(
          AppConstants.authSessionStorageKey,
          jsonEncode(clientSession.toJson()),
        );
        when(() => repository.getCurrentUser()).thenThrow(
          const ApiException(
            'Unauthorized',
            statusCode: 401,
            type: ApiErrorType.unauthorized,
          ),
        );

        await controller.restoreSession();

        expect(controller.state.status, AuthStatus.unauthenticated);
        expect(controller.state.failure?.kind, AuthErrorKind.sessionExpired);
        expect(
          await storage.readString(AppConstants.authSessionStorageKey),
          isNull,
        );
      },
    );

    test('clears corrupt stored payload cleanly', () async {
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
    test('authenticates, normalizes email, and persists session', () async {
      when(() => repository.login(any()))
          .thenAnswer((_) async => clientSession);

      final ok = await controller.login(
        email: '  Ahmed@Herafy.EG ',
        password: 'Password1',
      );

      expect(ok, isTrue);
      expect(controller.state.isAuthenticated, isTrue);
      expect(controller.state.session, clientSession);

      final captured =
          verify(() => repository.login(captureAny())).captured.single
              as LoginRequest;
      expect(captured.email, 'ahmed@herafy.eg');
    });

    test(
      'blocks duplicate concurrent login submissions while loading',
      () async {
        final completer = Completer<AuthSession>();
        when(() => repository.login(any())).thenAnswer((_) => completer.future);

        final firstCall = controller.login(
          email: 'ahmed@herafy.eg',
          password: 'Password1',
        );
        expect(controller.state.isLoading, isTrue);

        final secondResult = await controller.login(
          email: 'ahmed@herafy.eg',
          password: 'Password1',
        );
        expect(secondResult, isFalse);

        completer.complete(clientSession);
        expect(await firstCall, isTrue);
        verify(() => repository.login(any())).called(1);
      },
    );

    test('maps 401 unconfirmed email to emailNotVerified and recovers into OTP on 429 Retry-After', () async {
      when(() => repository.login(any())).thenThrow(
        const ApiException(
          'Email is not confirmed. Please confirm your email before logging in.',
          statusCode: 401,
          type: ApiErrorType.unauthorized,
        ),
      );
      when(() => repository.resendConfirmation(any())).thenThrow(
        const ApiException(
          'Please wait 37 seconds.',
          statusCode: 429,
          type: ApiErrorType.rateLimited,
          retryAfterSeconds: 37,
        ),
      );

      final ok = await controller.login(
        email: 'ahmed@herafy.eg',
        password: 'Password1',
      );
      expect(ok, isFalse);
      expect(controller.state.failure?.kind, AuthErrorKind.emailNotVerified);
      expect(controller.state.failure?.emailForAction, 'ahmed@herafy.eg');

      // Clicking recovery CTA during cooldown opens OTP screen synced to 37s.
      final recovered = await controller.initiateEmailVerification(
        'ahmed@herafy.eg',
      );
      expect(recovered, isTrue);
      expect(controller.state.hasPendingOtp, isTrue);
      expect(controller.state.otpResendSecondsRemaining, 37);
    });
  });

  group('Registration, Email OTP verification & resend countdown', () {
    test('rejects Administrator registration on mobile', () async {
      final ok = await controller.register(
        fullName: 'Admin',
        email: 'admin@herafy.eg',
        phoneNumber: '01019482731',
        password: 'Password1',
        role: UserRole.administrator,
      );

      expect(ok, isFalse);
      expect(controller.state.failure, isNotNull);
      verifyZeroInteractions(repository);
    });

    test('registers Craftsman, counts down OTP timer, resends at 0, and confirms email', () async {
      when(() => repository.register(any())).thenAnswer(
        (_) async => const RegisterResponse(
          message: 'Registration successful.',
          email: 'mohamed@herafy.eg',
        ),
      );
      when(() => repository.resendConfirmation(any()))
          .thenAnswer((_) async => 'Confirmation code sent.');
      when(() => repository.confirmEmail(any()))
          .thenAnswer((_) async => 'Email confirmed successfully.');

      final registered = await controller.register(
        fullName: 'محمد علي',
        email: 'Mohamed@Herafy.eg',
        phoneNumber: '٠١١١٢٣٤٥٦٧٨',
        password: 'Password1',
        role: UserRole.serviceProvider,
      );

      expect(registered, isTrue);
      expect(controller.state.hasPendingOtp, isTrue);
      expect(controller.state.pendingVerification?.email, 'mohamed@herafy.eg');
      expect(controller.state.otpResendSecondsRemaining, 2);

      final req =
          verify(() => repository.register(captureAny())).captured.single
              as RegisterRequest;
      expect(req.role, UserRole.serviceProvider);
      expect(req.toJson()['role'], 'Craftsman');
      expect(req.phoneNumber, '01112345678');

      // Resend blocked while cooldown > 0.
      expect(await controller.resendConfirmationOtp(), isFalse);
      verifyNever(() => repository.resendConfirmation(any()));

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(controller.state.otpResendSecondsRemaining, 0);

      expect(await controller.resendConfirmationOtp(), isTrue);
      expect(controller.state.otpResendSecondsRemaining, 2);
      verify(() => repository.resendConfirmation(any())).called(1);

      // Confirm email normalizes Arabic digits and transitions to Login info notice.
      final confirmed = await controller.verifyEmailOtp('٤٨٢٩١٠');
      expect(confirmed, isTrue);
      expect(controller.state.hasPendingOtp, isFalse);
      expect(controller.state.infoMessage, isNotNull);
      expect(controller.state.prefilledEmail, 'mohamed@herafy.eg');
    });
  });

  group('Forgot Password -> Verified 2-Stage Reset Password flow', () {
    test(
      'rejects invalid reset code on Stage 1, unlocks Stage 2 on 200, keeps Stage 2 on weak password, and completes reset',
      () async {
        when(() => repository.requestPasswordReset(any()))
            .thenAnswer((_) async => 'Received');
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
        when(
          () => repository.resetPassword(
            any(
              that: isA<ResetPasswordRequest>().having(
                (ResetPasswordRequest r) => r.newPassword,
                'newPassword',
                'weakpass1',
              ),
            ),
          ),
        ).thenThrow(
          const ApiException(
            "Passwords must have at least one uppercase ('A'-'Z').",
            statusCode: 400,
            type: ApiErrorType.validation,
          ),
        );
        when(
          () => repository.resetPassword(
            any(
              that: isA<ResetPasswordRequest>().having(
                (ResetPasswordRequest r) => r.newPassword,
                'newPassword',
                'NewPassword1',
              ),
            ),
          ),
        ).thenAnswer((_) async => 'Password has been reset successfully.');

        expect(await controller.requestPasswordReset('ahmed@herafy.eg'), isTrue);
        expect(controller.state.canResetPassword, isTrue);
        expect(controller.state.hasVerifiedResetCode, isFalse);

        // Wrong code stays on Stage 1.
        expect(await controller.verifyResetCode('000000'), isFalse);
        expect(controller.state.hasVerifiedResetCode, isFalse);
        expect(controller.state.failure?.kind, AuthErrorKind.otpInvalid);

        // Valid code (Arabic digits normalized) unlocks Stage 2.
        expect(await controller.verifyResetCode('٤٨٢٩١٠'), isTrue);
        expect(controller.state.hasVerifiedResetCode, isTrue);
        expect(controller.state.verifiedResetCode, '482910');

        // Weak password rejection preserves verifiedResetCode so user retries on Stage 2.
        expect(
          await controller.resetPassword(
            newPassword: 'weakpass1',
            confirmPassword: 'weakpass1',
          ),
          isFalse,
        );
        expect(controller.state.hasVerifiedResetCode, isTrue);
        expect(controller.state.failure?.kind, AuthErrorKind.generic);

        // Strong password succeeds using stored verifiedResetCode.
        expect(
          await controller.resetPassword(
            newPassword: 'NewPassword1',
            confirmPassword: 'NewPassword1',
          ),
          isTrue,
        );
        expect(controller.state.passwordResetCompleted, isTrue);
        expect(controller.state.canResetPassword, isFalse);
        expect(controller.state.hasVerifiedResetCode, isFalse);

        final capturedReset = verify(
          () => repository.resetPassword(captureAny()),
        ).captured;
        final finalReq = capturedReset.last as ResetPasswordRequest;
        expect(finalReq.code, '482910');
        expect(finalReq.confirmPassword, 'NewPassword1');

        controller.acknowledgePasswordResetSuccess();
        expect(controller.state.passwordResetCompleted, isFalse);
      },
    );

    test(
      'returns from Stage 2 to Stage 1 if reset-password reports expired or invalid OTP',
      () async {
        when(() => repository.requestPasswordReset(any()))
            .thenAnswer((_) async => 'Received');
        when(() => repository.verifyResetCode(any()))
            .thenAnswer((_) async => 'Reset code is valid.');
        when(() => repository.resetPassword(any())).thenThrow(
          const ApiException(
            'Invalid or expired reset code.',
            statusCode: 400,
            type: ApiErrorType.validation,
          ),
        );

        expect(await controller.requestPasswordReset('ahmed@herafy.eg'), isTrue);
        expect(await controller.verifyResetCode('482910'), isTrue);
        expect(controller.state.hasVerifiedResetCode, isTrue);

        expect(
          await controller.resetPassword(
            newPassword: 'NewPassword1',
            confirmPassword: 'NewPassword1',
          ),
          isFalse,
        );
        expect(controller.state.hasVerifiedResetCode, isFalse);
        expect(controller.state.failure?.kind, AuthErrorKind.otpInvalid);
      },
    );
  });

  group('Stateless Logout & 401 session expiry', () {
    test('logout clears storage and resets state', () async {
      when(() => repository.login(any()))
          .thenAnswer((_) async => clientSession);

      await controller.login(email: 'ahmed@herafy.eg', password: 'Password1');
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
        when(() => repository.login(any()))
            .thenAnswer((_) async => clientSession);

        await controller.login(email: 'ahmed@herafy.eg', password: 'Password1');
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
