import 'package:dio/dio.dart';

import 'package:flutter_application_1/core/constants/api_endpoints.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/core/services/logger_service.dart';

/// Callback returning the active bearer access token, if any.
typedef AccessTokenProvider = Future<String?> Function();

/// Callback triggered whenever an authenticated request returns HTTP 401.
typedef UnauthorizedCallback = Future<void> Function();

/// Concrete [ApiClient] implementation backed by `dio`.
///
/// Centralizes timeouts, JSON headers, bearer token attachment, 401 session
/// expiry hooks, 409 conflict & 429 `Retry-After` handling, and safe error
/// mapping without ever logging credentials or tokens.
class DioApiClient implements ApiClient {
  /// Creates a [DioApiClient].
  DioApiClient({
    Dio? dio,
    String baseUrl = ApiEndpoints.baseUrl,
    Duration timeout = AppConstants.requestTimeout,
    this._tokenProvider,
    this._onUnauthorized,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: timeout,
               sendTimeout: timeout,
               receiveTimeout: timeout,
               headers: const <String, dynamic>{
                 'Accept': 'application/json',
                 'Content-Type': 'application/json',
               },
             ),
           );

  final Dio _dio;
  final AccessTokenProvider? _tokenProvider;
  final UnauthorizedCallback? _onUnauthorized;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    return _send(
      () async => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: await _buildOptions(headers),
      ),
      method: 'GET',
      path: path,
    );
  }

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    return _send(
      () async => _dio.post<dynamic>(
        path,
        data: body,
        options: await _buildOptions(headers),
      ),
      method: 'POST',
      path: path,
    );
  }

  @override
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    return _send(
      () async => _dio.put<dynamic>(
        path,
        data: body,
        options: await _buildOptions(headers),
      ),
      method: 'PUT',
      path: path,
    );
  }

  @override
  Future<void> delete(String path, {Map<String, String>? headers}) async {
    await _send(
      () async =>
          _dio.delete<dynamic>(path, options: await _buildOptions(headers)),
      method: 'DELETE',
      path: path,
    );
  }

  Future<Options> _buildOptions(Map<String, String>? extraHeaders) async {
    final mergedHeaders = <String, dynamic>{...?extraHeaders};
    if (_tokenProvider != null && !mergedHeaders.containsKey('Authorization')) {
      final token = await _tokenProvider();
      if (token != null && token.isNotEmpty) {
        mergedHeaders['Authorization'] = 'Bearer $token';
      }
    }
    return Options(headers: mergedHeaders.isEmpty ? null : mergedHeaders);
  }

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() request, {
    required String method,
    required String path,
  }) async {
    try {
      final response = await request();
      return _normalizeResponseData(response.data);
    } on DioException catch (error) {
      final mapped = await _mapDioException(error, method: method, path: path);
      throw mapped;
    } catch (_) {
      LoggerService.error(
        'Unexpected non-Dio transport error on $method $path',
        tag: 'API',
      );
      throw const ApiException(
        'حدث خطأ غير متوقع أثناء الاتصال بالخادم.',
        type: ApiErrorType.unknown,
      );
    }
  }

  Map<String, dynamic> _normalizeResponseData(dynamic data) {
    if (data == null) return const <String, dynamic>{};
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map(
        (dynamic key, dynamic value) => MapEntry(key.toString(), value),
      );
    }
    return <String, dynamic>{'data': data};
  }

  Future<ApiException> _mapDioException(
    DioException error, {
    required String method,
    required String path,
  }) async {
    final statusCode = error.response?.statusCode;
    LoggerService.warning(
      'HTTP failure on $method $path (type: ${error.type}, status: $statusCode)',
      tag: 'API',
    );

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          'انتهت مهلة الاتصال بالخادم. يرجى المحاولة مرة أخرى.',
          type: ApiErrorType.timeout,
        );
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        if (error.response == null) {
          return const ApiException(
            'تعذر الوصول إلى الخادم. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.',
            type: ApiErrorType.network,
          );
        }
        break;
      case DioExceptionType.cancel:
        return const ApiException(
          'تم إلغاء الطلب.',
          type: ApiErrorType.unknown,
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          'تعذر التحقق من أمان الاتصال بالخادم.',
          type: ApiErrorType.network,
        );
      case DioExceptionType.badResponse:
        break;
    }

    final payload = _normalizeResponseData(error.response?.data);
    final serverMessage = _extractMessage(payload);
    final errorCode = _extractErrorCode(payload);
    final fieldErrors = _extractFieldErrors(payload);
    final retryAfterSeconds = _extractRetryAfter(error.response?.headers);

    if (statusCode == 401) {
      final hadAuthHeader =
          error.requestOptions.headers['Authorization'] != null ||
          error.requestOptions.headers['authorization'] != null;
      if (hadAuthHeader || path != ApiEndpoints.authLogin) {
        await _onUnauthorized?.call();
      }
      return ApiException(
        serverMessage ?? 'انتهت جلسة العمل أو بيانات الدخول غير صحيحة.',
        statusCode: 401,
        type: ApiErrorType.unauthorized,
        errorCode: errorCode,
        fieldErrors: fieldErrors,
      );
    }

    if (statusCode == 403) {
      return ApiException(
        serverMessage ?? 'ليس لديك صلاحية تنفيذ هذا الإجراء.',
        statusCode: 403,
        type: ApiErrorType.forbidden,
        errorCode: errorCode,
        fieldErrors: fieldErrors,
      );
    }

    if (statusCode == 409) {
      return ApiException(
        serverMessage ?? 'البيانات المدخلة مسجلة بالفعل.',
        statusCode: 409,
        type: ApiErrorType.conflict,
        errorCode: errorCode,
        fieldErrors: fieldErrors,
      );
    }

    if (statusCode == 429) {
      return ApiException(
        serverMessage ?? 'تجاوزت الحد المسموح للمحاولات. يرجى المحاولة لاحقاً.',
        statusCode: 429,
        type: ApiErrorType.rateLimited,
        errorCode: errorCode,
        retryAfterSeconds: retryAfterSeconds,
      );
    }

    if (statusCode == 400 || statusCode == 422) {
      return ApiException(
        serverMessage ?? 'يرجى مراجعة البيانات المدخلة والمحاولة مرة أخرى.',
        statusCode: statusCode,
        type: ApiErrorType.validation,
        errorCode: errorCode,
        fieldErrors: fieldErrors,
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return ApiException(
        'حدث خطأ مؤقت في الخادم. يرجى المحاولة لاحقاً.',
        statusCode: statusCode,
        type: ApiErrorType.server,
        errorCode: errorCode,
      );
    }

    return ApiException(
      serverMessage ?? 'تعذر إتمام الطلب في الوقت الحالي.',
      statusCode: statusCode,
      type: ApiErrorType.unknown,
      errorCode: errorCode,
      fieldErrors: fieldErrors,
    );
  }

  String? _extractMessage(Map<String, dynamic> payload) {
    final candidates = <dynamic>[
      payload['detail'],
      payload['message'],
      payload['title'],
      payload['error'],
    ];
    for (final candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }

  String? _extractErrorCode(Map<String, dynamic> payload) {
    final candidates = <dynamic>[
      payload['errorCode'],
      payload['code'],
      payload['title'],
    ];
    for (final candidate in candidates) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return null;
  }

  int? _extractRetryAfter(Headers? headers) {
    final raw = headers?.value('retry-after') ?? headers?.value('Retry-After');
    if (raw == null) return null;
    final parsed = int.tryParse(raw.trim());
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  Map<String, List<String>> _extractFieldErrors(Map<String, dynamic> payload) {
    final rawErrors = payload['errors'];
    if (rawErrors is! Map) return const <String, List<String>>{};

    final parsed = <String, List<String>>{};
    rawErrors.forEach((dynamic key, dynamic value) {
      final field = key.toString();
      if (value is List) {
        final messages = value
            .map((dynamic e) => e.toString().trim())
            .where((String s) => s.isNotEmpty)
            .toList(growable: false);
        if (messages.isNotEmpty) {
          parsed[field] = messages;
        }
      } else if (value is String && value.trim().isNotEmpty) {
        parsed[field] = <String>[value.trim()];
      }
    });
    return parsed;
  }
}
