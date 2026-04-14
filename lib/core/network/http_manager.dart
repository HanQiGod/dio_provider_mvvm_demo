import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../services/notification_service.dart';
import '../../services/token_manager.dart';
import 'api_response.dart';
import 'app_exception.dart';
import 'interceptors/app_error_interceptor.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/refresh_interceptor.dart';
import 'mock/mock_server.dart';
import 'mock/mock_server_adapter.dart';

class HttpManager {
  HttpManager({
    required TokenManager tokenManager,
    required NotificationService notificationService,
    required MockServer mockServer,
  }) : _tokenManager = tokenManager,
       _notificationService = notificationService {
    _dio = Dio(_baseOptions);
    _refreshDio = Dio(_baseOptions);

    _dio.httpClientAdapter = MockServerAdapter(mockServer);
    _refreshDio.httpClientAdapter = MockServerAdapter(mockServer);

    _tokenManager.attachRefreshDio(_refreshDio);
    _addInterceptors();
  }

  final TokenManager _tokenManager;
  final NotificationService _notificationService;

  late final Dio _dio;
  late final Dio _refreshDio;

  static final BaseOptions _baseOptions = BaseOptions(
    baseUrl: 'https://mock.flutter.demo',
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 12),
    sendTimeout: const Duration(seconds: 12),
    receiveDataWhenStatusError: true,
    headers: {Headers.contentTypeHeader: Headers.jsonContentType},
  );

  void _addInterceptors() {
    _dio.interceptors.add(AuthInterceptor(_tokenManager));
    _dio.interceptors.add(
      RefreshInterceptor(dio: _dio, tokenManager: _tokenManager),
    );
    _dio.interceptors.add(AppErrorInterceptor(_notificationService));

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
        ),
      );
    }
  }

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(Object? json) fromJson,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _parseResponse(response, fromJson);
    } catch (error) {
      throw _mapError(error);
    }
  }

  Future<T> post<T>(
    String path, {
    dynamic data,
    required T Function(Object? json) fromJson,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data);
      return _parseResponse(response, fromJson);
    } catch (error) {
      throw _mapError(error);
    }
  }

  Future<void> postVoid(String path, {dynamic data}) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data);
      _ensureSuccess(response);
    } catch (error) {
      throw _mapError(error);
    }
  }

  T _parseResponse<T>(
    Response<dynamic> response,
    T Function(Object? json) fromJson,
  ) {
    final raw = response.data;
    if (raw is! Map<String, dynamic>) {
      throw const UnknownException('响应格式异常，无法解析');
    }

    final parsed = ApiResponse<T>.fromJson(raw, fromJson);
    if (!parsed.isSuccess) {
      throw BusinessException(code: parsed.code, message: parsed.message);
    }
    if (parsed.data == null) {
      throw const UnknownException('响应体为空');
    }
    return parsed.data as T;
  }

  void _ensureSuccess(Response<dynamic> response) {
    final raw = response.data;
    if (raw is! Map<String, dynamic>) {
      throw const UnknownException('响应格式异常，无法解析');
    }

    final parsed = ApiResponse<void>.fromJson(raw, null);
    if (!parsed.isSuccess) {
      throw BusinessException(code: parsed.code, message: parsed.message);
    }
  }

  AppException _mapError(Object error) {
    if (error is AppException) {
      return error;
    }

    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const NetworkException('网络连接超时，请稍后再试');
        case DioExceptionType.connectionError:
          return const NetworkException('网络连接失败，请检查网络');
        case DioExceptionType.badResponse:
          if (error.response?.statusCode == 401) {
            return const UnauthorizedException('登录状态已失效，请重新登录');
          }
          return ServerException('服务器异常：${error.response?.statusCode ?? '-'}');
        case DioExceptionType.cancel:
          return const UnknownException('请求已取消');
        default:
          return UnknownException(error.message ?? '未知网络错误');
      }
    }

    return UnknownException(error.toString());
  }
}
