import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/local_meal_repository.dart';
import '../domain/meal_repository.dart';

final mealRepositoryProvider = Provider((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return LocalMealRepository(uid: uid);
});

final mealsForDayProvider = StreamProvider.autoDispose.family((ref, dayKey) {
  final repository = ref.watch(mealRepositoryProvider);
  if (repository == null) return const Stream.empty();
  return repository.watchMealsForDay(dayKey.toString());
});

final mealsInRangeProvider = StreamProvider.autoDispose.family((ref, range) {
  final repository = ref.watch(mealRepositoryProvider);
  if (repository == null) return const Stream.empty();
  final mapRange = range is Map ? range : const {};
  final startValue = mapRange['start'];
  final endValue = mapRange['end'];
  if (startValue is DateTime && endValue is DateTime) {
    return repository.watchMealsInRange(startValue, endValue);
  }
  return const Stream.empty();
});

final recentMealsProvider = StreamProvider.autoDispose.family((ref, limit) {
  final repository = ref.watch(mealRepositoryProvider);
  if (repository == null) return const Stream.empty();
  final parsedLimit = limit is int ? limit : 30;
  return repository.watchRecentMeals(limit: parsedLimit);
});

final syncStatusProvider = StreamProvider((ref) {
  return Stream.value(SyncStatus.synced);
});