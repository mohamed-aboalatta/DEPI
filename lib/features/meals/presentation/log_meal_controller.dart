import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../ai/presentation/ai_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../nutrition/domain/nutrition_calculator.dart';
import '../../nutrition/domain/nutrition_info.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/food_item.dart';
import '../domain/meal.dart';
import 'meal_providers.dart';

enum LogMealStatus { idle, analyzing, review, saving, saved, error }

class LogMealState {
  const LogMealState({
    this.status = LogMealStatus.idle,
    this.description = '',
    this.mealType = MealType.snack,
    this.items = const [],
    this.advice = '',
    this.imageBase64,
    this.error,
  });

  final LogMealStatus status;
  final String description;
  final MealType mealType;
  final List items;
  final String advice;
  final String? imageBase64;
  final Object? error;

  LogMealState copyWith({
    LogMealStatus? status,
    String? description,
    MealType? mealType,
    List? items,
    String? advice,
    String? imageBase64,
    Object? error,
  }) => LogMealState(
    status: status ?? this.status,
    description: description ?? this.description,
    mealType: mealType ?? this.mealType,
    items: items ?? this.items,
    advice: advice ?? this.advice,
    imageBase64: imageBase64 ?? this.imageBase64,
    error: error,
  );
}

/// Unit-testable Notifier for analyze/edit/save meal transitions.
class LogMealController extends Notifier {
  int _requestId = 0;

  @override
  LogMealState build() => const LogMealState();

  void updateDescription(String value) {
    state = state.copyWith(
      description: value,
      error: null,
      status: state.status == LogMealStatus.error ? LogMealStatus.idle : state.status,
    );
  }

  void updateMealType(MealType value) {
    state = state.copyWith(mealType: value);
  }

  Future analyze() async {
    final trimmed = state.description.trim();
    if (trimmed.length < 3) return;

    final id = ++_requestId;
    state = state.copyWith(
      status: LogMealStatus.analyzing,
      imageBase64: null,
      error: null,
    );
    try {
      final profile = await ref.read(profileProvider.future);
      if (profile == null) throw StateError('Profile is required.');
      final analysis = await ref
          .read(aiServiceProvider)
          .analyzeMeal(
        description: trimmed,
        profile: profile,
        type: state.mealType,
      );
      if (id != _requestId) return;
      state = state.copyWith(
        status: LogMealStatus.review,
        items: List.from(analysis.items),
        advice: analysis.advice,
        imageBase64: analysis.imageBase64,
        error: null,
      );
    } on Object catch (error) {
      if (id == _requestId) {
        state = state.copyWith(status: LogMealStatus.error, error: error);
      }
    }
  }

  void cancel() {
    ++_requestId;
    state = state.copyWith(status: LogMealStatus.idle, error: null);
  }

  void setManualItems(List items) {
    state = state.copyWith(
      status: LogMealStatus.review,
      items: List.from(items),
      error: null,
    );
  }

  void addManualItem() {
    const defaultItem = FoodItem(
      name: 'Additional item',
      quantity: 100,
      unit: 'g',
      nutrition: NutritionInfo(
        calories: 150,
        proteinG: 8,
        carbsG: 18,
        fatG: 5,
      ),
      source: FoodSource.manual,
    );
    final updated = List.from(state.items);
    updated.add(defaultItem);
    state = state.copyWith(
      status: LogMealStatus.review,
      items: updated,
    );
  }

  void editItem(int index, FoodItem item) {
    if (index < 0 || index >= state.items.length) return;
    final updated = List.from(state.items);
    updated[index] = item;
    state = state.copyWith(items: updated);
  }

  void removeItem(int index) {
    if (index < 0 || index >= state.items.length) return;
    final updated = List.from(state.items);
    updated.removeAt(index);
    state = state.copyWith(items: updated);
  }

  Future save() async {
    if (state.status == LogMealStatus.saving) return;
    state = state.copyWith(status: LogMealStatus.saving, error: null);

    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      state = state.copyWith(
        status: LogMealStatus.error,
        error: StateError('Sign in before saving.'),
      );
      return;
    }

    var calories = 0.0;
    var protein = 0.0;
    var carbs = 0.0;
    var fat = 0.0;
    var fiber = 0.0;
    var sugar = 0.0;
    var sodium = 0.0;

    final typedItems = [];
    for (final rawItem in state.items) {
      if (rawItem is FoodItem) {
        typedItems.add(rawItem);
        calories += rawItem.nutrition.calories;
        protein += rawItem.nutrition.proteinG;
        carbs += rawItem.nutrition.carbsG;
        fat += rawItem.nutrition.fatG;
        fiber += rawItem.nutrition.fiberG;
        sugar += rawItem.nutrition.sugarG;
        sodium += rawItem.nutrition.sodiumMg;
      }
    }

    final now = DateTime.now();
    final totals = NutritionInfo(
      calories: calories,
      proteinG: protein,
      carbsG: carbs,
      fatG: fat,
      fiberG: fiber,
      sugarG: sugar,
      sodiumMg: sodium,
    );

    final score = NutritionCalculator.healthScore(nutrition: totals);
    final cleanDescription = state.description.trim().isNotEmpty
        ? state.description.trim()
        : 'Logged meal';

    final meal = Meal(
      id: const Uuid().v4(),
      description: cleanDescription,
      mealType: state.mealType,
      loggedAt: now,
      dayKey:
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
      items: List.from(typedItems),
      totals: totals,
      healthScore: score,
      aiAdvice: state.advice,
      updatedAt: now,
      imageBase64: state.imageBase64,
    );

    final repository = ref.read(mealRepositoryProvider);
    if (repository == null) {
      state = state.copyWith(
        status: LogMealStatus.error,
        error: StateError('Meal storage is unavailable.'),
      );
      return;
    }

    await repository.addMeal(meal);
    state = state.copyWith(
      status: LogMealStatus.saved,
      description: '',
      items: const [],
      advice: '',
      imageBase64: null,
      error: null,
    );
  }
}