import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/meal.dart';
import '../domain/meal_repository.dart';

/// SharedPreferences-backed local meal repository with immediate initial emission.
class LocalMealRepository implements MealRepository {
  LocalMealRepository({required this.uid}) {
    _load();
  }

  final String uid;
  final StreamController<List<Meal>> _controller =
  StreamController<List<Meal>>.broadcast();
  List<Meal> _meals = [];
  bool _hasLoaded = false;

  String get _key => 'nutrivision.$uid.meals';

  Stream<List<Meal>> _replayStream() async* {
    if (_hasLoaded) {
      yield List<Meal>.unmodifiable(_meals);
    }
    yield* _controller.stream;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _meals = decoded
              .whereType()
              .map((map) {
            final normalized = Map<String, Object?>.from(map);
            final id = normalized['id'] as String? ?? '';
            return Meal.fromMap(id, normalized);
          })
              .where((meal) => meal.id.isNotEmpty)
              .toList();
        }
      }
    } finally {
      _hasLoaded = true;
      if (!_controller.isClosed) {
        _controller.add(List<Meal>.unmodifiable(_meals));
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(
        _meals.map((meal) {
          final map = meal.toMap();
          map['id'] = meal.id;
          return map;
        }).toList(),
      ),
    );
    _hasLoaded = true;
    if (!_controller.isClosed) {
      _controller.add(List<Meal>.unmodifiable(_meals));
    }
  }

  @override
  Stream<List<Meal>> watchMealsForDay(String dayKey) => _replayStream().map(
        (meals) => meals.where((meal) => meal.dayKey == dayKey).toList(),
  );

  @override
  Stream<List<Meal>> watchMealsInRange(DateTime start, DateTime end) {
    final startKey =
        '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';
    final endKey =
        '${end.year}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';
    return _replayStream().map(
          (meals) => meals.where((meal) {
        return meal.dayKey.compareTo(startKey) >= 0 &&
            meal.dayKey.compareTo(endKey) <= 0;
      }).toList(),
    );
  }

  @override
  Stream<List<Meal>> watchRecentMeals({int limit = 30}) =>
      _replayStream().map(
            (meals) =>
            (List<Meal>.from(meals)
              ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt)))
                .take(limit)
                .toList(),
      );

  @override
  Future<Meal?> getMeal(String id) async {
    if (!_hasLoaded) {
      await _load();
    }
    for (final meal in _meals) {
      if (meal.id == id) return meal;
    }
    return null;
  }

  @override
  Future<void> addMeal(Meal meal) async {
    if (!_hasLoaded) {
      await _load();
    }
    _meals = [meal, ..._meals.where((item) => item.id != meal.id)];
    await _save();
  }

  @override
  Future<void> updateMeal(Meal meal) async {
    if (!_hasLoaded) {
      await _load();
    }
    _meals = _meals.map((item) => item.id == meal.id ? meal : item).toList();
    await _save();
  }

  @override
  Future<void> deleteMeal(String id) async {
    if (!_hasLoaded) {
      await _load();
    }
    _meals = _meals.where((meal) => meal.id != id).toList();
    await _save();
  }
}