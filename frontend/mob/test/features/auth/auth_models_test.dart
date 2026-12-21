import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/constants/api_endpoints.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/auth_user.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('UserRole', () {
    test(
      'parses Backend roles (Customer, Craftsman, Admin) and blocks dual roles',
      () {
        expect(UserRole.fromJson('Customer'), UserRole.client);
        expect(UserRole.fromJson('Craftsman'), UserRole.serviceProvider);
        expect(UserRole.fromJson('Admin'), UserRole.administrator);
        expect(UserRole.fromRolesList(<String>['Customer']), UserRole.client);
        expect(
          UserRole.fromRolesList(<String>['Craftsman']),
          UserRole.serviceProvider,
        );
        expect(
          UserRole.fromRolesList(<String>['Admin']),
          UserRole.administrator,
        );
        expect(UserRole.client.toBackendRole(), 'Customer');
        expect(UserRole.serviceProvider.toBackendRole(), 'Craftsman');
        expect(UserRole.administrator.toBackendRole(), 'Admin');
        expect(UserRole.client.homeRoute, AppRoutes.clientHome);
        expect(UserRole.serviceProvider.homeRoute, AppRoutes.providerHome);
        expect(UserRole.administrator.homeRoute, AppRoutes.adminUnsupported);
        expect(() => UserRole.fromJson('DualRole'), throwsFormatException);
        expect(
          () => UserRole.fromRolesList(<String>['Customer', 'Craftsman']),
          throwsFormatException,
        );
      },
    );
  });

  group('AuthUser & AuthSession', () {
    test('parses flat Backend AuthResponse and redacts tokens in toString', () {
      final expiry = DateTime.utc(2099, 1, 1, 12, 0, 0);
      final backendJson = <String, dynamic>{
        'token': 'super-secret-jwt-token',
        'expiresAt': expiry.toIso8601String(),
        'userId': 'u-backend-1',
        'fullName': 'أحمد حسن',
        'email': 'ahmed@herafy.eg',
        'roles': <String>['Craftsman'],
      };

      final session = AuthSession.fromJson(backendJson);
      expect(session.accessToken, 'super-secret-jwt-token');
      expect(session.expiresAt, expiry);
      expect(session.isExpired, isFalse);
      expect(session.user.id, 'u-backend-1');
      expect(session.user.fullName, 'أحمد حسن');
      expect(session.user.email, 'ahmed@herafy.eg');
      expect(session.user.role, UserRole.serviceProvider);

      // Round-trip via local storage JSON.
      final roundTripped = AuthSession.fromJson(session.toJson());
      expect(roundTripped, session);

      // Token redacted from toString().
      expect(session.toString(), isNot(contains('super-secret-jwt-token')));
    });

    test('parses Backend CurrentUserResponse from GET /api/auth/me', () {
      final user = AuthUser.fromJson(<String, dynamic>{
        'userId': 'u-me-1',
        'fullName': 'محمد علي',
        'email': 'mohamed@herafy.eg',
        'roles': <String>['Customer'],
      });
      expect(user.id, 'u-me-1');
      expect(user.fullName, 'محمد علي');
      expect(user.email, 'mohamed@herafy.eg');
      expect(user.role, UserRole.client);
    });
  });

  group('AuthFailure.fromApiException (Backend ProblemDetails mapping)', () {
    test('maps 401 unconfirmed vs invalid, 409 conflict, 429 retry-after, and 400 OTP', () {
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'Invalid email or password.',
            statusCode: 401,
            type: ApiErrorType.unauthorized,
          ),
        ).kind,
        AuthErrorKind.invalidCredentials,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'Email is not confirmed. Please confirm your email before logging in.',
            statusCode: 401,
            type: ApiErrorType.unauthorized,
          ),
          emailForAction: 'ahmed@herafy.eg',
        ),
        const AuthFailure.emailNotVerified(email: 'ahmed@herafy.eg'),
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'An account with this email address already exists.',
            statusCode: 409,
            type: ApiErrorType.conflict,
            errorCode: 'Email already exists',
          ),
        ).kind,
        AuthErrorKind.conflict,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'Invalid or expired code.',
            statusCode: 400,
            type: ApiErrorType.validation,
          ),
          isOtpContext: true,
        ).kind,
        AuthErrorKind.otpInvalid,
      );
      final rateLimit = AuthFailure.fromApiException(
        const ApiException(
          'Please wait 45 seconds before trying again.',
          statusCode: 429,
          type: ApiErrorType.rateLimited,
          retryAfterSeconds: 45,
        ),
      );
      expect(rateLimit.kind, AuthErrorKind.rateLimited);
      expect(rateLimit.retryAfterSeconds, 45);
      expect(rateLimit.message, contains('45'));
      expect(
        AuthFailure.fromApiException(
          const ApiException('err', type: ApiErrorType.network),
        ).kind,
        AuthErrorKind.networkError,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException('err', type: ApiErrorType.notConfigured),
        ).kind,
        AuthErrorKind.backendContractPending,
      );
    });
  });

  group('RemoteAuthRepository', () {
    late _MockApiClient apiClient;

    setUp(() {
      apiClient = _MockApiClient();
    });

    test('fails honestly when endpoints explicitly set to null', () async {
      final repo = RemoteAuthRepository(apiClient: apiClient, endpoints: null);

      await expectLater(
        () => repo.login(
          const LoginRequest(email: 'a@herafy.eg', password: 'Password1'),
        ),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.type,
            'type',
            ApiErrorType.notConfigured,
          ),
        ),
      );
      verifyZeroInteractions(apiClient);
    });

    test(
      'wires default AuthEndpointConfig.herafy paths for login and /me',
      () async {
        when(
          () =>
              apiClient.post(ApiEndpoints.authLogin, body: any(named: 'body')),
        ).thenAnswer(
          (_) async => <String, dynamic>{
            'token': 'jwt-1',
            'expiresAt': DateTime.utc(2099, 1, 1).toIso8601String(),
            'userId': 'u-1',
            'fullName': 'أحمد حسن',
            'email': 'ahmed@herafy.eg',
            'roles': <String>['Customer'],
          },
        );
        when(() => apiClient.get(ApiEndpoints.authMe)).thenAnswer(
          (_) async => <String, dynamic>{
            'userId': 'u-1',
            'fullName': 'أحمد حسن',
            'email': 'ahmed@herafy.eg',
            'roles': <String>['Customer'],
          },
        );

        final repo = RemoteAuthRepository(apiClient: apiClient);
        final session = await repo.login(
          const LoginRequest(email: 'ahmed@herafy.eg', password: 'Password1'),
        );
        expect(session.accessToken, 'jwt-1');
        expect(session.user.role, UserRole.client);

        final me = await repo.getCurrentUser();
        expect(me.email, 'ahmed@herafy.eg');

        when(
          () => apiClient.post(
            ApiEndpoints.authVerifyResetCode,
            body: any(named: 'body'),
          ),
        ).thenAnswer(
          (_) async => <String, dynamic>{'message': 'Reset code is valid.'},
        );
        final verifyMsg = await repo.verifyResetCode(
          const VerifyResetCodeRequest(email: 'ahmed@herafy.eg', code: '482910'),
        );
        expect(verifyMsg, 'Reset code is valid.');
      },
    );
  });
}
