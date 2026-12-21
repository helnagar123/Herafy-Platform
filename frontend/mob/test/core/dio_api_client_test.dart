import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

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

  ResponseBody jsonResponse(Map<String, dynamic> body, int statusCode) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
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

    test('triggers onUnauthorized callback on HTTP 401', () async {
      var unauthorizedCalled = false;
      final adapter = _FakeHttpClientAdapter(
        (RequestOptions options) async => jsonResponse(<String, dynamic>{
          'message': 'Token expired',
          'code': 'SESSION_EXPIRED',
        }, 401),
      );
      final client = DioApiClient(
        dio: createDioWithAdapter(adapter),
        onUnauthorized: () async {
          unauthorizedCalled = true;
        },
      );

      await expectLater(
        () => client.get('/protected'),
        throwsA(
          isA<ApiException>()
              .having(
                (ApiException e) => e.type,
                'type',
                ApiErrorType.unauthorized,
              )
              .having((ApiException e) => e.statusCode, 'statusCode', 401)
              .having(
                (ApiException e) => e.errorCode,
                'errorCode',
                'SESSION_EXPIRED',
              ),
        ),
      );
      expect(unauthorizedCalled, isTrue);
    });

    test(
      'parses ASP.NET Core ValidationProblemDetails fieldErrors on 422',
      () async {
        final adapter = _FakeHttpClientAdapter(
          (RequestOptions options) async => jsonResponse(<String, dynamic>{
            'title': 'بيانات غير صحيحة',
            'code': 'VALIDATION_ERROR',
            'errors': <String, dynamic>{
              'phoneNumber': <String>['رقم الهاتف مسجل بالفعل'],
            },
          }, 422),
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
                .having((ApiException e) => e.statusCode, 'statusCode', 422)
                .having(
                  (ApiException e) => e.fieldErrors['phoneNumber'],
                  'fieldErrors',
                  <String>['رقم الهاتف مسجل بالفعل'],
                ),
          ),
        );
      },
    );

    test('maps 429 rateLimited and 500 server failures safely', () async {
      final rateAdapter = _FakeHttpClientAdapter(
        (RequestOptions options) async =>
            jsonResponse(<String, dynamic>{'code': 'RATE_LIMITED'}, 429),
      );
      final rateClient = DioApiClient(dio: createDioWithAdapter(rateAdapter));

      await expectLater(
        () => rateClient.post('/login'),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.type,
            'type',
            ApiErrorType.rateLimited,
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
