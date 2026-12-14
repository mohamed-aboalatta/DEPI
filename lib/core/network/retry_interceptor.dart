import 'dart:math';

import 'package:dio/dio.dart';

/// Retries eligible GET requests with bounded exponential backoff.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({this.maxAttempts = 3, this.random});

  final int maxAttempts;
  final Random? random;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final retryableStatus = (status != null && status >= 500) || status == 429;
    final retryableType =
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError;
    final method = err.requestOptions.method.toUpperCase();
    final attempt = err.requestOptions.extra['retryAttempt'] as int? ?? 0;
    if (method != 'GET' ||
        (!retryableStatus && !retryableType) ||
        attempt >= maxAttempts) {
      handler.next(err);
      return;
    }
    err.requestOptions.extra['retryAttempt'] = attempt + 1;
    final retryAfter = _retryAfter(err);
    final jitter = (random ?? Random()).nextDouble() * 200;
    final delay =
        retryAfter ??
        Duration(
          milliseconds: (pow(2, attempt) * 300).round() + jitter.round(),
        );
    await Future<void>.delayed(delay);
    try {
      final response = await Dio().fetch<Map<String, dynamic>>(
        err.requestOptions,
      );
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Duration? _retryAfter(DioException error) {
    final value = error.response?.headers.value('retry-after');
    if (value == null) return null;
    final seconds = int.tryParse(value);
    if (seconds != null) return Duration(seconds: seconds);
    final date = DateTime.tryParse(value);
    if (date != null) {
      return date.difference(DateTime.now());
    }
    return null;
  }
}
