import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only request logging with sensitive query and header redaction.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final stopwatch = Stopwatch()..start();
      options.extra['__loggingStopwatch'] = stopwatch;
      debugPrint('HTTP ${options.method} ${_safeUrl(options)}');
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      final stopwatch =
          response.requestOptions.extra['__loggingStopwatch'] as Stopwatch?;
      final duration = stopwatch?.elapsedMilliseconds;
      debugPrint(
        'HTTP ${response.statusCode} ${_safeUrl(response.requestOptions)}'
        '${duration == null ? '' : ' ${duration}ms'}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        'HTTP ${err.response?.statusCode ?? 'error'} '
        '${_safeUrl(err.requestOptions)}',
      );
    }
    handler.next(err);
  }

  String _safeUrl(RequestOptions options) {
    final query = options.queryParameters.entries
        .where((entry) => !entry.key.toLowerCase().contains('key'))
        .map((entry) => '${entry.key}=[redacted]')
        .join('&');
    final path = options.path.replaceAll(
      RegExp(r'api_key=[^&]*', caseSensitive: false),
      'api_key=[redacted]',
    );
    return '$path${query.isEmpty ? '' : '?$query'}';
  }
}
