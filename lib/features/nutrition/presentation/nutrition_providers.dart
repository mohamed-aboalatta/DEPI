import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_key_interceptor.dart';
import '../../../core/network/cache_interceptor.dart';
import '../../../core/network/dio_factory.dart';
import '../../../core/network/error_mapping_interceptor.dart';
import '../../../core/network/logging_interceptor.dart';
import '../../../core/network/retry_interceptor.dart';
import '../data/nutrition_lookup_repository.dart';
import '../data/open_food_facts_service.dart';
import '../data/usda_food_data_service.dart';

final usdaDioProvider = Provider<Dio>((ref) {
  return DioFactory.create(
    baseUrl: 'https://api.nal.usda.gov/fdc/v1',
    interceptors: [
      ApiKeyInterceptor(
        apiKey: AppConfig.usdaApiKey.isEmpty
            ? (kDebugMode ? 'DEMO_KEY' : '')
            : AppConfig.usdaApiKey,
      ),
      CacheInterceptor(),
      RetryInterceptor(),
      LoggingInterceptor(),
      ErrorMappingInterceptor(),
    ],
  );
});

final openFoodFactsDioProvider = Provider<Dio>((ref) {
  return DioFactory.create(
    baseUrl: 'https://world.openfoodfacts.org',
    interceptors: [
      ApiKeyInterceptor(apiKey: ''),
      CacheInterceptor(),
      RetryInterceptor(),
      LoggingInterceptor(),
      ErrorMappingInterceptor(),
    ],
  );
});

final nutritionLookupRepositoryProvider = Provider<NutritionLookupRepository>((
  ref,
) {
  return NutritionLookupRepository(
    usda: UsdaFoodDataService(ref.watch(usdaDioProvider)),
    openFoodFacts: OpenFoodFactsService(ref.watch(openFoodFactsDioProvider)),
  );
});
