import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/core/services/logger_service.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';
import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/auth_state.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';

/// Application-wide authentication state controller using [ChangeNotifier].
///
/// Aligned with the authoritative `Herafy.API` Module 1 contract:
/// - Session restoration validated via `GET /api/auth/me`
/// - Email + password login (`POST /api/auth/login`)
/// - `Customer` / `Craftsman` registration (`POST /api/auth/register`)
/// - 6-digit email confirmation (`POST /api/auth/confirm-email`) & resend
///   (`POST /api/auth/resend-confirmation`) with `Retry-After` cooldown sync
/// - Forgot password (`POST /api/auth/forgot-password`) + atomic password reset
///   (`POST /api/auth/reset-password`)
/// - Stateless local logout and 401 session-expiry handling
class AuthController extends ChangeNotifier {
  /// Creates an [AuthController].
  AuthController({
    required this._repository,
    required this._storage,
    AuthState initialState = const AuthState(),
    this._otpCooldownSeconds = AppConstants.otpResendCooldownSeconds,
    this._timerTick = const Duration(seconds: 1),
  }) : _state = initialState;

  final AuthRepository _repository;
  final StorageService _storage;
  final int _otpCooldownSeconds;
  final Duration _timerTick;

  AuthState _state;
  Timer? _otpTimer;
  String? _pendingRestoreToken;
  bool _disposed = false;

  /// Current immutable authentication state.
  AuthState get state => _state;

  /// Active bearer token for attaching to authenticated API requests.
  String? get accessToken =>
      _state.session?.accessToken ?? _pendingRestoreToken;

  /// Restores any previously persisted session from [StorageService] at boot
  /// and validates it against `GET /api/auth/me`.
  Future<void> restoreSession() async {
    if (_state.status == AuthStatus.restoring) return;
    _emit(_state.copyWith(status: AuthStatus.restoring, clearFailure: true));

    AuthSession? storedSession;
    try {
      final raw = await _storage.readString(AppConstants.authSessionStorageKey);
      if (raw == null || raw.trim().isEmpty) {
        _emit(
          _state.copyWith(
            status: AuthStatus.unauthenticated,
            clearSession: true,
          ),
        );
        return;
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Stored session is not a JSON object.');
      }

      storedSession = AuthSession.fromJson(decoded);
      if (storedSession.isExpired) {
        LoggerService.warning(
          'Stored session JWT has expired locally; clearing session.',
          tag: 'AUTH',
        );
        await _storage.remove(AppConstants.authSessionStorageKey);
        _emit(
          _state.copyWith(
            status: AuthStatus.unauthenticated,
            clearSession: true,
            failure: const AuthFailure.sessionExpired(),
          ),
        );
        return;
      }

      _pendingRestoreToken = storedSession.accessToken;
      final liveUser = await _repository.getCurrentUser();
      final refreshedSession = storedSession.copyWith(user: liveUser);
      await _persistSession(refreshedSession);

      LoggerService.info(
        'Restored and verified session for role ${refreshedSession.user.role.toJson()}',
        tag: 'AUTH',
      );
      _emit(
        _state.copyWith(
          status: AuthStatus.authenticated,
          session: refreshedSession,
          clearFailure: true,
        ),
      );
    } on ApiException catch (error) {
      if (error.type == ApiErrorType.unauthorized ||
          error.type == ApiErrorType.forbidden) {
        LoggerService.warning(
          'Persisted session rejected by /api/auth/me; clearing session.',
          tag: 'AUTH',
        );
        await _storage.remove(AppConstants.authSessionStorageKey);
        _emit(
          _state.copyWith(
            status: AuthStatus.unauthenticated,
            clearSession: true,
            failure: const AuthFailure.sessionExpired(),
          ),
        );
        return;
      }

      // Offline/transient network failure: retain valid non-expired cached session.
      if (storedSession != null && !storedSession.isExpired) {
        LoggerService.warning(
          'Unable to reach /api/auth/me during restore; keeping cached non-expired session.',
          tag: 'AUTH',
        );
        _emit(
          _state.copyWith(
            status: AuthStatus.authenticated,
            session: storedSession,
            clearFailure: true,
          ),
        );
        return;
      }

      await _storage.remove(AppConstants.authSessionStorageKey);
      _emit(
        _state.copyWith(status: AuthStatus.unauthenticated, clearSession: true),
      );
    } catch (_) {
      LoggerService.warning(
        'Stored session could not be restored; clearing local session.',
        tag: 'AUTH',
      );
      await _storage.remove(AppConstants.authSessionStorageKey);
      _emit(
        _state.copyWith(status: AuthStatus.unauthenticated, clearSession: true),
      );
    } finally {
      _pendingRestoreToken = null;
    }
  }

  /// Signs in with [email] and [password] via `POST /api/auth/login`.
  Future<bool> login({required String email, required String password}) async {
    if (_state.isLoading) return false;
    final normalizedEmail = Validators.normalizeEmail(email);

    _emit(
      _state.copyWith(
        isLoading: true,
        clearFailure: true,
        clearInfoMessage: true,
        passwordResetCompleted: false,
      ),
    );

    try {
      final session = await _repository.login(
        LoginRequest(email: normalizedEmail, password: password),
      );

      await _persistSession(session);
      _cancelOtpTimer();
      _emit(
        _state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
          isLoading: false,
          clearPendingVerification: true,
          clearPasswordReset: true,
          clearInfoMessage: true,
          clearPrefilledEmail: true,
          clearFailure: true,
          otpResendSecondsRemaining: 0,
        ),
      );
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            emailForAction: normalizedEmail,
          ),
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: const AuthFailure(
            kind: AuthErrorKind.generic,
            title: 'تعذر تسجيل الدخول',
            message: 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.',
          ),
        ),
      );
      return false;
    }
  }

  /// Registers a new `Customer` ([UserRole.client]) or `Craftsman`
  /// ([UserRole.serviceProvider]) account via `POST /api/auth/register`.
  Future<bool> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required UserRole role,
  }) async {
    if (_state.isLoading) return false;
    if (role == UserRole.administrator) {
      _emit(
        _state.copyWith(
          failure: const AuthFailure(
            kind: AuthErrorKind.generic,
            title: 'نوع الحساب غير مسموح',
            message: 'لا يمكن إنشاء حساب مدير من تطبيق الهاتف.',
          ),
        ),
      );
      return false;
    }

    final normalizedEmail = Validators.normalizeEmail(email);
    final normalizedPhone = Validators.normalizePhone(phoneNumber);
    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      final response = await _repository.register(
        RegisterRequest(
          fullName: fullName.trim(),
          email: normalizedEmail,
          phoneNumber: normalizedPhone,
          password: password,
          role: role,
        ),
      );

      final targetEmail = response.email.trim().isNotEmpty
          ? Validators.normalizeEmail(response.email)
          : normalizedEmail;

      _startOtpChallenge(
        PendingEmailVerification(email: targetEmail, role: role),
      );
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            emailForAction: normalizedEmail,
          ),
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: const AuthFailure(
            kind: AuthErrorKind.generic,
            title: 'تعذر إنشاء الحساب',
            message: 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.',
          ),
        ),
      );
      return false;
    }
  }

  /// Initiates email OTP verification for an unconfirmed account
  /// (e.g., from the `emailNotVerified` alert action on Login).
  ///
  /// If Backend returns `429` because a code was already sent within the last
  /// 60 seconds, still opens the verification step synced to `Retry-After` so
  /// the user can immediately enter the code already in their inbox.
  Future<bool> initiateEmailVerification(String email) async {
    if (_state.isLoading) return false;
    final normalizedEmail = Validators.normalizeEmail(email);
    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      await _repository.resendConfirmation(
        ResendConfirmationRequest(email: normalizedEmail),
      );
      _startOtpChallenge(PendingEmailVerification(email: normalizedEmail));
      return true;
    } on ApiException catch (error) {
      if (error.type == ApiErrorType.rateLimited &&
          error.retryAfterSeconds != null &&
          error.retryAfterSeconds! > 0) {
        _startOtpChallenge(
          PendingEmailVerification(email: normalizedEmail),
          cooldownOverrideSeconds: error.retryAfterSeconds,
        );
        return true;
      }
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            emailForAction: normalizedEmail,
          ),
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: const AuthFailure.networkError(),
        ),
      );
      return false;
    }
  }

  /// Confirms the user's email address with the 6-digit [code] via
  /// `POST /api/auth/confirm-email`.
  ///
  /// Backend returns `{ message }` without a JWT; on success this sets an
  /// informative Arabic banner and pre-fills the confirmed email on Login.
  Future<bool> verifyEmailOtp(String code) async {
    final pending = _state.pendingVerification;
    if (_state.isLoading || pending == null) return false;

    final normalizedCode = Validators.normalizeDigits(code).trim();
    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      await _repository.confirmEmail(
        ConfirmEmailRequest(email: pending.email, code: normalizedCode),
      );

      _cancelOtpTimer();
      _emit(
        _state.copyWith(
          status: AuthStatus.unauthenticated,
          isLoading: false,
          clearPendingVerification: true,
          otpResendSecondsRemaining: 0,
          infoMessage: 'تم تأكيد بريدك الإلكتروني بنجاح. يمكنك الآن تسجيل الدخول إلى حسابك.',
          prefilledEmail: pending.email,
          clearFailure: true,
        ),
      );
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            emailForAction: pending.email,
            isOtpContext: true,
          ),
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: const AuthFailure.otpInvalid(),
        ),
      );
      return false;
    }
  }

  /// Requests a fresh email confirmation code via `POST /api/auth/resend-confirmation`.
  Future<bool> resendConfirmationOtp() async {
    final pending = _state.pendingVerification;
    if (_state.isLoading ||
        pending == null ||
        _state.otpResendSecondsRemaining > 0) {
      return false;
    }

    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      await _repository.resendConfirmation(
        ResendConfirmationRequest(email: pending.email),
      );
      _startOtpChallenge(pending);
      return true;
    } on ApiException catch (error) {
      if (error.type == ApiErrorType.rateLimited &&
          error.retryAfterSeconds != null &&
          error.retryAfterSeconds! > 0) {
        _startCountdown(error.retryAfterSeconds!);
      }
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            emailForAction: pending.email,
            isOtpContext: true,
          ),
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: const AuthFailure.networkError(),
        ),
      );
      return false;
    }
  }

  /// Requests a password-reset email OTP via `POST /api/auth/forgot-password`
  /// and transitions into unified `ResetPasswordScreen`.
  Future<bool> requestPasswordReset(String email) async {
    if (_state.isLoading) return false;
    final normalizedEmail = Validators.normalizeEmail(email);
    _emit(
      _state.copyWith(
        isLoading: true,
        clearFailure: true,
        clearInfoMessage: true,
        clearPasswordReset: true,
        passwordResetCompleted: false,
      ),
    );

    try {
      await _repository.requestPasswordReset(
        ForgotPasswordRequest(email: normalizedEmail),
      );
      _cancelOtpTimer();
      _emit(
        _state.copyWith(
          isLoading: false,
          passwordResetEmail: normalizedEmail,
          passwordResetCompleted: false,
          otpResendSecondsRemaining: _otpCooldownSeconds,
          clearFailure: true,
        ),
      );
      _startCountdown(_otpCooldownSeconds);
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            emailForAction: normalizedEmail,
          ),
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: const AuthFailure.networkError(),
        ),
      );
      return false;
    }
  }

  /// Resends the password-reset email OTP once cooldown reaches zero.
  Future<bool> resendPasswordResetCode() async {
    final email = _state.passwordResetEmail;
    if (_state.isLoading ||
        email == null ||
        email.isEmpty ||
        _state.otpResendSecondsRemaining > 0) {
      return false;
    }

    _emit(
      _state.copyWith(
        isLoading: true,
        clearVerifiedResetCode: true,
        clearFailure: true,
      ),
    );
    try {
      await _repository.requestPasswordReset(
        ForgotPasswordRequest(email: email),
      );
      _emit(
        _state.copyWith(
          isLoading: false,
          clearVerifiedResetCode: true,
          otpResendSecondsRemaining: _otpCooldownSeconds,
          clearFailure: true,
        ),
      );
      _startCountdown(_otpCooldownSeconds);
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            emailForAction: email,
            isResetContext: true,
          ),
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: const AuthFailure.networkError(),
        ),
      );
      return false;
    }
  }

  /// Verifies the 6-digit password reset [code] against Backend
  /// `POST /api/auth/verify-reset-code` before unlocking the new-password stage.
  Future<bool> verifyResetCode(String code) async {
    if (_state.isLoading || !_state.canResetPassword) return false;

    final email = _state.passwordResetEmail!;
    final normalizedCode = Validators.normalizeDigits(code).trim();
    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      await _repository.verifyResetCode(
        VerifyResetCodeRequest(email: email, code: normalizedCode),
      );
      _emit(
        _state.copyWith(
          isLoading: false,
          verifiedResetCode: normalizedCode,
          clearFailure: true,
        ),
      );
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          clearVerifiedResetCode: true,
          failure: AuthFailure.fromApiException(
            error,
            emailForAction: email,
            isResetContext: true,
          ),
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          clearVerifiedResetCode: true,
          failure: const AuthFailure.otpInvalid(),
        ),
      );
      return false;
    }
  }

  /// Clears the verified reset OTP to return from Stage 2 (New Password)
  /// back to Stage 1 (OTP Entry).
  void clearVerifiedResetCode() {
    if (_state.verifiedResetCode == null && _state.failure == null) return;
    _emit(_state.copyWith(clearVerifiedResetCode: true, clearFailure: true));
  }

  /// Submits the verified reset [code] and [newPassword] via
  /// `POST /api/auth/reset-password`.
  Future<bool> resetPassword({
    String? code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (_state.isLoading || !_state.canResetPassword) return false;

    final email = _state.passwordResetEmail!;
    final effectiveCode = Validators.normalizeDigits(
      code ?? _state.verifiedResetCode ?? '',
    ).trim();
    if (effectiveCode.isEmpty) return false;

    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      await _repository.resetPassword(
        ResetPasswordRequest(
          email: email,
          code: effectiveCode,
          newPassword: newPassword,
          confirmPassword: confirmPassword,
        ),
      );
      _cancelOtpTimer();
      _emit(
        _state.copyWith(
          isLoading: false,
          clearPasswordReset: true,
          otpResendSecondsRemaining: 0,
          passwordResetCompleted: true,
          prefilledEmail: email,
          clearFailure: true,
        ),
      );
      return true;
    } on ApiException catch (error) {
      final failure = AuthFailure.fromApiException(
        error,
        emailForAction: email,
        isResetContext: true,
      );
      final shouldReturnToCodeStage =
          failure.kind == AuthErrorKind.otpInvalid ||
          failure.kind == AuthErrorKind.otpExpired ||
          failure.kind == AuthErrorKind.rateLimited;
      _emit(
        _state.copyWith(
          isLoading: false,
          clearVerifiedResetCode: shouldReturnToCodeStage,
          failure: failure,
        ),
      );
      return false;
    } catch (_) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: const AuthFailure(
            kind: AuthErrorKind.generic,
            title: 'تعذر حفظ كلمة المرور الجديدة',
            message: 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.',
          ),
        ),
      );
      return false;
    }
  }

  /// Marks the password-reset success screen as acknowledged before returning to Login.
  void acknowledgePasswordResetSuccess() {
    if (!_state.passwordResetCompleted) return;
    _emit(_state.copyWith(passwordResetCompleted: false, clearFailure: true));
  }

  /// Cancels an active email confirmation OTP step when navigating back.
  void cancelPendingOtp() {
    _cancelOtpTimer();
    if (_state.pendingVerification == null &&
        _state.otpResendSecondsRemaining == 0) {
      return;
    }
    _emit(
      _state.copyWith(
        clearPendingVerification: true,
        otpResendSecondsRemaining: 0,
        clearFailure: true,
      ),
    );
  }

  /// Cancels an active password reset step when navigating back.
  void cancelPasswordReset() {
    _cancelOtpTimer();
    if (_state.passwordResetEmail == null &&
        _state.otpResendSecondsRemaining == 0) {
      return;
    }
    _emit(
      _state.copyWith(
        clearPasswordReset: true,
        otpResendSecondsRemaining: 0,
        clearFailure: true,
      ),
    );
  }

  /// Clears the currently displayed authentication error banner.
  void clearError() {
    if (_state.failure == null) return;
    _emit(_state.copyWith(clearFailure: true));
  }

  /// Clears the positive info banner on Login.
  void clearInfoMessage() {
    if (_state.infoMessage == null) return;
    _emit(_state.copyWith(clearInfoMessage: true));
  }

  /// Signs out the current user and clears persisted JWT tokens locally
  /// (Backend uses stateless JWT without a server-side logout endpoint).
  Future<void> logout() async {
    _cancelOtpTimer();
    await _storage.remove(AppConstants.authSessionStorageKey);
    _emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Handles an unauthorized (HTTP 401) response for an active session.
  Future<void> handleSessionExpired() async {
    if (!_state.isAuthenticated) return;
    _cancelOtpTimer();
    await _storage.remove(AppConstants.authSessionStorageKey);
    _emit(
      const AuthState(
        status: AuthStatus.unauthenticated,
        failure: AuthFailure.sessionExpired(),
      ),
    );
  }

  void _startOtpChallenge(
    PendingEmailVerification challenge, {
    int? cooldownOverrideSeconds,
  }) {
    final seconds = cooldownOverrideSeconds ?? _otpCooldownSeconds;
    _cancelOtpTimer();
    _emit(
      _state.copyWith(
        isLoading: false,
        pendingVerification: challenge,
        otpResendSecondsRemaining: seconds,
        clearFailure: true,
      ),
    );
    _startCountdown(seconds);
  }

  void _startCountdown(int seconds) {
    _cancelOtpTimer();
    if (seconds <= 0) return;

    if (_state.otpResendSecondsRemaining != seconds) {
      _emit(_state.copyWith(otpResendSecondsRemaining: seconds));
    }

    _otpTimer = Timer.periodic(_timerTick, (Timer timer) {
      if (_disposed) {
        timer.cancel();
        return;
      }
      final next = _state.otpResendSecondsRemaining - 1;
      if (next <= 0) {
        timer.cancel();
        _otpTimer = null;
        _emit(_state.copyWith(otpResendSecondsRemaining: 0));
      } else {
        _emit(_state.copyWith(otpResendSecondsRemaining: next));
      }
    });
  }

  void _cancelOtpTimer() {
    _otpTimer?.cancel();
    _otpTimer = null;
  }

  Future<void> _persistSession(AuthSession session) async {
    await _storage.writeString(
      AppConstants.authSessionStorageKey,
      jsonEncode(session.toJson()),
    );
  }

  void _emit(AuthState nextState) {
    if (_disposed) return;
    _state = nextState;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelOtpTimer();
    super.dispose();
  }
}
