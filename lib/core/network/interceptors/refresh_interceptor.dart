import 'package:dio/dio.dart';

import '../../../services/token_manager.dart';

class RefreshInterceptor extends Interceptor {
  RefreshInterceptor({required this.dio, required this.tokenManager});

  final Dio dio;
  final TokenManager tokenManager;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_shouldRetry(err)) {
      handler.next(err);
      return;
    }

    final newToken = await tokenManager.refreshAccessToken();
    if (newToken == null) {
      handler.next(err);
      return;
    }

    try {
      final requestOptions = err.requestOptions;
      final nextHeaders = Map<String, dynamic>.from(requestOptions.headers);
      nextHeaders['Authorization'] = 'Bearer $newToken';

      final response = await dio.request<dynamic>(
        requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        cancelToken: requestOptions.cancelToken,
        options: Options(
          method: requestOptions.method,
          headers: nextHeaders,
          contentType: requestOptions.contentType,
          responseType: requestOptions.responseType,
          sendTimeout: requestOptions.sendTimeout,
          receiveTimeout: requestOptions.receiveTimeout,
          extra: {...requestOptions.extra, '_retried': true},
          followRedirects: requestOptions.followRedirects,
          maxRedirects: requestOptions.maxRedirects,
          persistentConnection: requestOptions.persistentConnection,
          receiveDataWhenStatusError: requestOptions.receiveDataWhenStatusError,
          validateStatus: requestOptions.validateStatus,
          listFormat: requestOptions.listFormat,
        ),
      );
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(err);
    }
  }

  bool _shouldRetry(DioException err) {
    final statusCode = err.response?.statusCode;
    final requestPath = err.requestOptions.path;
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;

    if (statusCode != 401 || alreadyRetried) {
      return false;
    }

    return requestPath != '/auth/login' &&
        requestPath != '/auth/refresh' &&
        requestPath != '/auth/logout';
  }
}
