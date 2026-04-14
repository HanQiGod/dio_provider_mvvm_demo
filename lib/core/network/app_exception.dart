abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BusinessException extends AppException {
  const BusinessException({required this.code, required String message})
    : super(message);

  final int code;

  @override
  String toString() => '业务异常($code): $message';
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class ServerException extends AppException {
  const ServerException(super.message);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message);
}

class UnknownException extends AppException {
  const UnknownException(super.message);
}
