import 'package:dio/dio.dart';

/// Creates HTTPS-only Dio clients for the app's external APIs.
abstract final class DioFactory {
  static Dio create({
    required String baseUrl,
    List<Interceptor> interceptors = const [],
  }) {
    assert(
      Uri.tryParse(baseUrl)?.scheme == 'https',
      'Nutrition API base URLs must use HTTPS.',
    );
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 10),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    // Intended order: ApiKey -> Cache -> Retry -> Logging -> ErrorMapping.
    dio.interceptors.addAll(interceptors);
    return dio;
  }
}
