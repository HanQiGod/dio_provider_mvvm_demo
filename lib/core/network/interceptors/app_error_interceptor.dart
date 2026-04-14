import 'package:dio/dio.dart';

import '../../../services/notification_service.dart';

class AppErrorInterceptor extends Interceptor {
  AppErrorInterceptor(this._notificationService);

  final NotificationService _notificationService;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.type == DioExceptionType.cancel) {
      handler.next(err);
      return;
    }

    final isUnauthorized = err.response?.statusCode == 401;
    final isFirstAttempt = err.requestOptions.extra['_retried'] != true;

    if (isUnauthorized && isFirstAttempt) {
      handler.next(err);
      return;
    }

    _notificationService.showError(_readableMessage(err));
    handler.next(err);
  }

  String _readableMessage(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '网络连接超时，请稍后重试';
      case DioExceptionType.connectionError:
        return '网络连接失败，请检查当前网络';
      case DioExceptionType.badResponse:
        if (err.response?.statusCode == 401) {
          return '登录状态已失效，请重新登录';
        }
        return '服务器异常：${err.response?.statusCode ?? '-'}';
      default:
        return err.message ?? '发生了未知网络错误';
    }
  }
}
