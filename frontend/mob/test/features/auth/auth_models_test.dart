import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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
    test('parses supported values and maps homeRoute accurately', () {
      expect(UserRole.fromJson('Client'), UserRole.client);
      expect(UserRole.fromJson('ServiceProvider'), UserRole.serviceProvider);
      expect(UserRole.fromJson('Administrator'), UserRole.administrator);
      expect(UserRole.client.homeRoute, AppRoutes.clientHome);
      expect(UserRole.serviceProvider.homeRoute, AppRoutes.providerHome);
      expect(UserRole.administrator.homeRoute, AppRoutes.adminUnsupported);
      expect(() => UserRole.fromJson('DualRole'), throwsFormatException);
    });
  });

  group('AuthUser & AuthSession', () {
    test(
      'serializes, deserializes, copies, and redacts tokens in toString',
      () {
        const user = AuthUser(
          id: 'u-1',
          phone: '01019482731',
          role: UserRole.client,
          displayName: 'حسن النجار',
        );
        const session = AuthSession(
          accessToken: 'super-secret-access-token',
          refreshToken: 'super-secret-refresh-token',
          user: user,
        );

        final roundTripped = AuthSession.fromJson(session.toJson());
        expect(roundTripped, session);
        expect(session.copyWith(accessToken: 'next').accessToken, 'next');

        final serializedString = session.toString();
        expect(serializedString, isNot(contains('super-secret-access-token')));
        expect(serializedString, isNot(contains('super-secret-refresh-token')));
      },
    );
  });

  group('AuthFailure.fromApiException (all 7 approved error states)', () {
    test('maps every approved error code and transport type accurately', () {
      expect(
        AuthFailure.fromApiException(
          const ApiException('err', type: ApiErrorType.unauthorized),
        ).kind,
        AuthErrorKind.invalidCredentials,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'err',
            type: ApiErrorType.forbidden,
            errorCode: 'PHONE_NOT_VERIFIED',
          ),
          phoneForAction: '01019482731',
        ),
        const AuthFailure.phoneNotVerified(phone: '01019482731'),
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'err',
            type: ApiErrorType.validation,
            errorCode: 'OTP_EXPIRED',
          ),
          isOtpContext: true,
        ).kind,
        AuthErrorKind.otpExpired,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'err',
            type: ApiErrorType.validation,
            errorCode: 'OTP_INVALID',
          ),
          isOtpContext: true,
        ).kind,
        AuthErrorKind.otpInvalid,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException('err', type: ApiErrorType.rateLimited),
        ).kind,
        AuthErrorKind.rateLimited,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'err',
            type: ApiErrorType.forbidden,
            errorCode: 'ACCOUNT_BANNED',
          ),
        ).kind,
        AuthErrorKind.accountBanned,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException('err', type: ApiErrorType.network),
        ).kind,
        AuthErrorKind.networkError,
      );
      expect(
        AuthFailure.fromApiException(
          const ApiException(
            'err',
            type: ApiErrorType.unauthorized,
            errorCode: 'SESSION_EXPIRED',
          ),
        ).kind,
        AuthErrorKind.sessionExpired,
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

    test(
      'fails honestly with ApiErrorType.notConfigured when endpoints absent',
      () async {
        final repo = RemoteAuthRepository(apiClient: apiClient);

        await expectLater(
          () => repo.login(
            const LoginRequest(phone: '01019482731', password: 'Password1'),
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
      },
    );

    test(
      'calls injected endpoint config when backend contracts are provided',
      () async {
        const config = AuthEndpointConfig(
          loginPath: '/api/auth/login',
          registerPath: '/api/auth/register',
          verifyOtpPath: '/api/auth/verify-otp',
          resendOtpPath: '/api/auth/resend-otp',
          forgotPasswordPath: '/api/auth/forgot-password',
          resetPasswordPath: '/api/auth/reset-password',
          logoutPath: '/api/auth/logout',
        );
        when(() => apiClient.post('/api/auth/login', body: any(named: 'body')))
            .thenAnswer(
              (_) async => <String, dynamic>{
                'accessToken': 'tok-1',
                'user': <String, dynamic>{
                  'id': 'u-1',
                  'phone': '01019482731',
                  'role': 'Client',
                },
              },
            );

        final repo = RemoteAuthRepository(
          apiClient: apiClient,
          endpoints: config,
        );
        final result = await repo.login(
          const LoginRequest(phone: '01019482731', password: 'Password1'),
        );

        expect(result.session?.accessToken, 'tok-1');
        expect(result.session?.user.role, UserRole.client);
      },
    );
  });
}
