import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Converts Dio/network failures to typed app exceptions.
class ErrorMappingInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    final AppException mapped;
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout) {
      mapped = const RequestTimeoutException();
    } else if (err.type == DioExceptionType.connectionError) {
      mapped = const NetworkException();
    } else if (status == 401 || status == 403) {
      mapped = const UnauthorizedException();
    } else if (status == 404) {
      mapped = const NotFoundException();
    } else if (status == 429) {
      mapped = const RateLimitException(null);
    } else if (status != null && status >= 500) {
      mapped = ServerException(status);
    } else if (status != null) {
      mapped = UnknownException('Request failed with status $status.');
    } else {
      mapped = const NetworkException();
    }
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: mapped,
      ),
    );
  }
}
