import 'package:dio/dio.dart';

/// A short-lived in-memory cache for idempotent GET requests.
class CacheInterceptor extends Interceptor {
  CacheInterceptor({this.ttl = const Duration(minutes: 10)});

  final Duration ttl;
  final Map<String, _CacheEntry> _entries = {};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method != 'GET') {
      handler.next(options);
      return;
    }
    if (options.extra['noCache'] == true) {
      handler.next(options);
      return;
    }
    final key = _key(options);
    final entry = _entries[key];
    if (entry != null && DateTime.now().difference(entry.createdAt) < ttl) {
      handler.resolve(entry.response);
      return;
    }
    _entries.remove(key);
    options.extra['__cacheKey'] = key;
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final key = response.requestOptions.extra['__cacheKey'];
    if (key is String) {
      _entries[key] = _CacheEntry(DateTime.now(), response);
    }
    handler.next(response);
  }

  String _key(RequestOptions options) {
    final query = options.queryParameters.entries
        .map((entry) => '${entry.key}=${entry.value}')
        .join('&');
    return '${options.uri.scheme}://${options.uri.host}${options.path}?$query';
  }
}

class _CacheEntry {
  const _CacheEntry(this.createdAt, this.response);

  final DateTime createdAt;
  final Response<dynamic> response;
}
