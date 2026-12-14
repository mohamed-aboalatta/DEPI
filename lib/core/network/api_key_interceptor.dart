import 'package:dio/dio.dart';

/// Adds a key to query parameters without logging or exposing it in source.
class ApiKeyInterceptor extends Interceptor {
  ApiKeyInterceptor({required this.apiKey, this.queryName = 'api_key'});

  final String apiKey;
  final String queryName;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (apiKey.isNotEmpty) {
      options.queryParameters = {...options.queryParameters, queryName: apiKey};
    }
    handler.next(options);
  }
}
