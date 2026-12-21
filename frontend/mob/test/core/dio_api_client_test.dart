import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/constants/api_endpoints.dart';
import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/core/services/dio_api_client.dart';

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final _AdapterHandler _handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  Dio createDioWithAdapter(_FakeHttpClientAdapter adapter) {
    final dio = Dio(BaseOptions(baseUrl: 'https://test.local'));
    dio.httpClientAdapter = adapter;
    return dio;
  }

  ResponseBody jsonResponse(
    Map<String, dynamic> body,
    int statusCode, {
    Map<String, List<String>>? extraHeaders,
  }) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        ...?extraHeaders,
      },
    );
  }

  group('DioApiClient', () {
    test('attaches Authorization Bearer header from tokenProvider', () async {
      final adapter = _FakeHttpClientAdapter(
        (RequestOptions options) async =>
            jsonResponse(<String, dynamic>{'ok': true}, 200),
      );
      final client = DioApiClient(
        dio: createDioWithAdapter(adapter),
        tokenProvider: () async => 'secret-jwt-token',
      );

      final result = await client.get('/health');

      expect(result['ok'], isTrue);
      expect(
        adapter.lastRequest?.headers['Authorization'],
        'Bearer secret-jwt-token',
      );
    });

    test('maps timeout errors to ApiErrorType.timeout', () async {
      final adapter = _FakeHttpClientAdapter((RequestOptions options) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        );
      });
      final client = DioApiClient(dio: createDioWithAdapter(adapter));

      await expectLater(
        () => client.post('/test'),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.type,
            'type',
            ApiErrorType.timeout,
          ),
        ),
      );
    });

    test('maps connectionError to ApiErrorType.network', () async {
      final adapter = _FakeHttpClientAdapter((RequestOptions options) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });
      final client = DioApiClient(dio: createDioWithAdapter(adapter));

      await expectLater(
        () => client.get('/test'),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.type,
            'type',
            ApiErrorType.network,
          ),
        ),
      );
    });

    test('triggers onUnauthorized on protected 401 but not anonymous /api/auth/login 401', () async {
      var unauthorizedCalled = false;
      final adapter = _FakeHttpClientAdapter(
        (RequestOptions options) async => jsonResponse(<String, dynamic>{
          'detail': 'Invalid email or password.',
          'title': 'Login failed',
        }, 401),
      );
      final client = DioApiClient(
        dio: createDioWithAdapter(adapter),
        onUnauthorized: () async {
          unauthorizedCalled = true;
        },
      );

      await expectLater(
        () => client.post(ApiEndpoints.authLogin),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.type,
            'type',
            ApiErrorType.unauthorized,
          ),
        ),
      );
      expect(unauthorizedCalled, isFalse);

      await expectLater(
        () => client.get(ApiEndpoints.authMe),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
      expect(unauthorizedCalled, isTrue);
    });

    test('parses ASP.NET Core ValidationProblemDetails fieldErrors on 400/422 and 409 conflict', () async {
      final adapter = _FakeHttpClientAdapter(
        (RequestOptions options) async => jsonResponse(<String, dynamic>{
          'title': 'One or more validation errors occurred.',
          'errors': <String, dynamic>{
            'Email': <String>['Invalid email format.'],
          },
        }, 400),
      );
      final client = DioApiClient(dio: createDioWithAdapter(adapter));

      await expectLater(
        () => client.post('/register', body: <String, dynamic>{}),
        throwsA(
          isA<ApiException>()
              .having(
                (ApiException e) => e.type,
                'type',
                ApiErrorType.validation,
              )
              .having((ApiException e) => e.statusCode, 'statusCode', 400)
              .having(
                (ApiException e) => e.fieldErrors['Email'],
                'fieldErrors',
                <String>['Invalid email format.'],
              ),
        ),
      );

      final conflictAdapter = _FakeHttpClientAdapter(
        (RequestOptions options) async => jsonResponse(<String, dynamic>{
          'title': 'Email already exists',
          'detail': 'An account with this email address already exists.',
        }, 409),
      );
      final conflictClient = DioApiClient(
        dio: createDioWithAdapter(conflictAdapter),
      );

      await expectLater(
        () => conflictClient.post('/api/auth/register'),
        throwsA(
          isA<ApiException>()
              .having((ApiException e) => e.type, 'type', ApiErrorType.conflict)
              .having((ApiException e) => e.statusCode, 'statusCode', 409),
        ),
      );
    });

    test('maps 429 rateLimited with Retry-After header and 500 server failures safely', () async {
      final rateAdapter = _FakeHttpClientAdapter(
        (RequestOptions options) async => jsonResponse(
          <String, dynamic>{
            'title': 'Too many requests',
            'detail': 'Please wait 42 seconds before trying again.',
          },
          429,
          extraHeaders: <String, List<String>>{
            'Retry-After': <String>['42'],
          },
        ),
      );
      final rateClient = DioApiClient(dio: createDioWithAdapter(rateAdapter));

      await expectLater(
        () => rateClient.post('/api/auth/resend-confirmation'),
        throwsA(
          isA<ApiException>()
              .having(
                (ApiException e) => e.type,
                'type',
                ApiErrorType.rateLimited,
              )
              .having(
                (ApiException e) => e.retryAfterSeconds,
                'retryAfterSeconds',
                42,
              ),
        ),
      );

      final serverAdapter = _FakeHttpClientAdapter(
        (RequestOptions options) async => jsonResponse(<String, dynamic>{
          'detail': 'Internal SQL exception stack trace',
        }, 500),
      );
      final serverClient = DioApiClient(
        dio: createDioWithAdapter(serverAdapter),
      );

      await expectLater(
        () => serverClient.get('/boom'),
        throwsA(
          isA<ApiException>()
              .having((ApiException e) => e.type, 'type', ApiErrorType.server)
              .having(
                (ApiException e) => e.message.contains('SQL'),
                'hides internal details',
                isFalse,
              ),
        ),
      );
    });
  });
}
