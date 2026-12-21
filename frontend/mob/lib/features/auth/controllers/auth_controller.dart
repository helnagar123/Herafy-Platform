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
/// Manages session restoration, login, registration, SMS OTP verification,
/// resend cooldown countdown, password reset lifecycle, logout, and 401
/// session-expiry handling.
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
  bool _disposed = false;

  /// Current immutable authentication state.
  AuthState get state => _state;

  /// Active bearer token for attaching to authenticated API requests.
  String? get accessToken => _state.session?.accessToken;

  /// Restores any previously persisted session from [StorageService] at boot.
  Future<void> restoreSession() async {
    if (_state.status == AuthStatus.restoring) return;
    _emit(_state.copyWith(status: AuthStatus.restoring, clearFailure: true));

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

      final session = AuthSession.fromJson(decoded);
      LoggerService.info(
        'Restored session for role ${session.user.role.toJson()}',
        tag: 'AUTH',
      );
      _emit(
        _state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
          clearFailure: true,
        ),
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
    }
  }

  /// Signs in with an Egyptian mobile [phone] and [password].
  ///
  /// Returns `true` if login succeeded (either authenticated or transitioned to OTP).
  Future<bool> login({required String phone, required String password}) async {
    if (_state.isLoading) return false;
    final normalizedPhone = Validators.normalizePhone(phone);

    _emit(
      _state.copyWith(
        isLoading: true,
        clearFailure: true,
        passwordResetCompleted: false,
      ),
    );

    try {
      final result = await _repository.login(
        LoginRequest(phone: normalizedPhone, password: password),
      );

      if (result.requiresOtp) {
        _startOtpChallenge(
          PendingOtpVerification(
            phone: normalizedPhone,
            purpose: OtpPurpose.registration,
          ),
        );
        return true;
      }

      final session = result.session;
      if (session == null) {
        _emit(
          _state.copyWith(
            isLoading: false,
            failure: const AuthFailure(
              kind: AuthErrorKind.generic,
              title: 'تعذر تسجيل الدخول',
              message: 'استجابة الخادم غير مكتملة. يرجى المحاولة مرة أخرى.',
            ),
          ),
        );
        return false;
      }

      await _persistSession(session);
      _cancelOtpTimer();
      _emit(
        _state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
          isLoading: false,
          clearPendingVerification: true,
          clearPasswordReset: true,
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
            phoneForAction: normalizedPhone,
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

  /// Registers a new [UserRole.client] or [UserRole.serviceProvider] account.
  ///
  /// Returns `true` when registration triggers OTP verification.
  Future<bool> register({
    required UserRole role,
    required String phone,
    required String password,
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

    final normalizedPhone = Validators.normalizePhone(phone);
    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      final result = await _repository.register(
        RegisterRequest(role: role, phone: normalizedPhone, password: password),
      );

      if (result.session != null && !result.requiresOtp) {
        await _persistSession(result.session!);
        _cancelOtpTimer();
        _emit(
          _state.copyWith(
            status: AuthStatus.authenticated,
            session: result.session,
            isLoading: false,
            clearPendingVerification: true,
            clearFailure: true,
            otpResendSecondsRemaining: 0,
          ),
        );
        return true;
      }

      _startOtpChallenge(
        PendingOtpVerification(
          phone: normalizedPhone,
          purpose: OtpPurpose.registration,
          role: role,
        ),
      );
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            phoneForAction: normalizedPhone,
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

  /// Initiates SMS verification for an existing unverified phone number
  /// (e.g., from the `phoneNotVerified` alert action on Login).
  Future<bool> initiatePhoneVerification(String phone) async {
    if (_state.isLoading) return false;
    final normalizedPhone = Validators.normalizePhone(phone);
    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      await _repository.resendOtp(
        ResendOtpRequest(
          phone: normalizedPhone,
          purpose: OtpPurpose.registration,
        ),
      );
      _startOtpChallenge(
        PendingOtpVerification(
          phone: normalizedPhone,
          purpose: OtpPurpose.registration,
        ),
      );
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            phoneForAction: normalizedPhone,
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

  /// Verifies the entered 6-digit SMS [code] for the active [PendingOtpVerification].
  ///
  /// Returns `true` when verification succeeded.
  Future<bool> verifyOtp(String code) async {
    final pending = _state.pendingVerification;
    if (_state.isLoading || pending == null) return false;

    final normalizedCode = Validators.normalizeDigits(code).trim();
    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      final result = await _repository.verifyOtp(
        OtpVerifyRequest(
          phone: pending.phone,
          code: normalizedCode,
          purpose: pending.purpose,
        ),
      );

      _cancelOtpTimer();

      if (pending.purpose == OtpPurpose.passwordReset) {
        final resetToken = result.resetToken;
        if (resetToken == null || resetToken.isEmpty) {
          _emit(
            _state.copyWith(
              isLoading: false,
              failure: const AuthFailure(
                kind: AuthErrorKind.generic,
                title: 'تعذر التحقق من الرمز',
                message: 'لم يتم استلام تصريح إعادة التعيين من الخادم.',
              ),
            ),
          );
          return false;
        }
        _emit(
          _state.copyWith(
            isLoading: false,
            clearPendingVerification: true,
            otpResendSecondsRemaining: 0,
            passwordResetPhone: pending.phone,
            passwordResetToken: resetToken,
            passwordResetCompleted: false,
            clearFailure: true,
          ),
        );
        return true;
      }

      if (result.session != null) {
        await _persistSession(result.session!);
        _emit(
          _state.copyWith(
            status: AuthStatus.authenticated,
            session: result.session,
            isLoading: false,
            clearPendingVerification: true,
            otpResendSecondsRemaining: 0,
            clearFailure: true,
          ),
        );
        return true;
      }

      _emit(
        _state.copyWith(
          status: AuthStatus.unauthenticated,
          isLoading: false,
          clearPendingVerification: true,
          otpResendSecondsRemaining: 0,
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
            phoneForAction: pending.phone,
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

  /// Requests a new SMS OTP code once the resend cooldown reaches zero.
  Future<bool> resendOtp() async {
    final pending = _state.pendingVerification;
    if (_state.isLoading ||
        pending == null ||
        _state.otpResendSecondsRemaining > 0) {
      return false;
    }

    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      await _repository.resendOtp(
        ResendOtpRequest(phone: pending.phone, purpose: pending.purpose),
      );
      _startOtpChallenge(pending);
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            phoneForAction: pending.phone,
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

  /// Requests a password-reset SMS OTP for the registered Egyptian [phone].
  Future<bool> requestPasswordReset(String phone) async {
    if (_state.isLoading) return false;
    final normalizedPhone = Validators.normalizePhone(phone);
    _emit(
      _state.copyWith(
        isLoading: true,
        clearFailure: true,
        clearPasswordReset: true,
        passwordResetCompleted: false,
      ),
    );

    try {
      await _repository.requestPasswordReset(
        ForgotPasswordRequest(phone: normalizedPhone),
      );
      _startOtpChallenge(
        PendingOtpVerification(
          phone: normalizedPhone,
          purpose: OtpPurpose.passwordReset,
        ),
      );
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(
            error,
            phoneForAction: normalizedPhone,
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

  /// Submits a new password after password-reset OTP verification.
  Future<bool> resetPassword(String newPassword) async {
    if (_state.isLoading || !_state.canResetPassword) return false;

    final phone = _state.passwordResetPhone!;
    final token = _state.passwordResetToken!;
    _emit(_state.copyWith(isLoading: true, clearFailure: true));

    try {
      await _repository.resetPassword(
        ResetPasswordRequest(
          phone: phone,
          resetToken: token,
          newPassword: newPassword,
        ),
      );
      _emit(
        _state.copyWith(
          isLoading: false,
          clearPasswordReset: true,
          passwordResetCompleted: true,
          clearFailure: true,
        ),
      );
      return true;
    } on ApiException catch (error) {
      _emit(
        _state.copyWith(
          isLoading: false,
          failure: AuthFailure.fromApiException(error),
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

  /// Cancels an active OTP step when navigating back.
  void cancelPendingOtp() {
    _cancelOtpTimer();
    _emit(
      _state.copyWith(
        clearPendingVerification: true,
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

  /// Signs out the current user and clears persisted session tokens.
  Future<void> logout() async {
    final refreshToken = _state.session?.refreshToken;
    _cancelOtpTimer();

    try {
      await _repository.logout(refreshToken: refreshToken);
    } catch (_) {
      // Always clear local session even if backend logout fails offline.
      LoggerService.warning(
        'Remote logout call failed; proceeding with local session cleanup.',
        tag: 'AUTH',
      );
    }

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

  void _startOtpChallenge(PendingOtpVerification challenge) {
    _cancelOtpTimer();
    _emit(
      _state.copyWith(
        isLoading: false,
        pendingVerification: challenge,
        otpResendSecondsRemaining: _otpCooldownSeconds,
        clearFailure: true,
      ),
    );

    if (_otpCooldownSeconds <= 0) return;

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
