# Task 4 — Domain models, Firestore repositories & nutrition calculator

## Goal
Build the data layer with **real-time Firestore sync** and the **pure nutrition calculation logic** (it will be heavily unit-tested in task14).

## Models (immutable, `Equatable`, `copyWith`, `toMap`/`fromMap`, Timestamp-safe)
- `NutritionInfo`: calories, proteinG, carbsG, fatG, fiberG, sugarG, sodiumMg (all `double`, default 0). Supports `+`, `*` (scale by servings), `zero`.
- `FoodItem`: name, quantity (double), unit (String), nutrition (`NutritionInfo`), source (`aiEstimate | usda | openFoodFacts | manual`).
- `MealType` enum: breakfast, lunch, dinner, snack.
- `Meal`: id, description, mealType, loggedAt, dayKey (`yyyy-MM-dd`), items (`List<FoodItem>`), totals (`NutritionInfo`), healthScore (1–10), aiAdvice, updatedAt.
- `DietaryRestriction` enum: vegetarian, vegan, glutenFree, dairyFree, nutFree, halal, kosher, keto, lowCarb, lowSodium, diabeticFriendly (each with display label + list of forbidden ingredient keywords used by task6 validation).
- `UserProfile`: uid, displayName, restrictions, allergies (`List<String>`), calorieGoal, proteinGoalG, carbsGoalG, fatGoalG, age?, sex?, heightCm?, weightKg?, activityLevel?, themeMode, createdAt.
- `Recipe`: id, title, description, ingredients (`List<RecipeIngredient>`), steps, prepMinutes, cookMinutes, servings, nutritionPerServing, tags, createdAt, isFavorite.
- `SnackAlternative`: originalName, name, whyBetter, nutritionPer100g or perServing, comparison deltas, prepTip.

## Repositories (`abstract` interface in domain, Firestore impl in data)
- Paths: `users/{uid}` (profile), `users/{uid}/meals/{mealId}`, `users/{uid}/recipes/{recipeId}`, `users/{uid}/favoriteAlternatives/{id}`, `users/{uid}/insights/{dayKey}`.
- `MealRepository`: `watchMealsForDay(dayKey)`, `watchMealsInRange(start, end)`, `watchRecentMeals({limit})`, `getMeal(id)`, `addMeal`, `updateMeal`, `deleteMeal`. All reads are **snapshot streams** (`snapshots(includeMetadataChanges: true)`) so UI updates instantly across devices.
- `SyncStatus` provider derived from snapshot metadata: `synced | pending | offline` (`hasPendingWrites`, `isFromCache`) — used by a small sync indicator widget.
- `ProfileRepository`: `watchProfile`, `saveProfile`, `deleteAllUserData`.
- `RecipeRepository`: `watchSaved`, `save`, `remove`.
- Use `FieldValue.serverTimestamp()` for `updatedAt`; `dayKey` computed in **local time** consistently via a `DateKeys` util.
- Riverpod providers for every repository + stream providers keyed by uid (auto-dispose, depend on `currentUidProvider`).

## `NutritionCalculator` (pure Dart, `features/nutrition/domain/nutrition_calculator.dart`, no Flutter imports)
- `sum(List<NutritionInfo>)`, `scale(info, factor)`, `perServing(total, servings)`.
- `caloriesFromMacros(p, c, f)` = `p*4 + c*4 + f*9`; `isCaloriesConsistent(info, tolerance = 0.15)` to detect bad AI data.
- `macroPercentages(info)` → % of calories from protein/carbs/fat (sum = 100, handle zero).
- `goalProgress(total, goal)` → 0..N (not clamped) + `remaining`.
- `dailyTotals(meals)`, `weeklySeries(meals, range)` (fills missing days with zero), `averagePerDay`.
- `healthScore(...)` deterministic fallback score (1–10) from fiber/sugar/sodium/macro balance, used when AI doesn't return one.
- `bmr/tdee` (Mifflin-St Jeor) + `suggestCalorieGoal` used by onboarding.
- Round only at presentation; keep full precision inside.
- Every function documented with a formula in the doc-comment.

## Acceptance Criteria
- [ ] Models round-trip `fromMap(toMap(x)) == x` (also verified by quick temp tests; real tests in task14).
- [ ] Add a meal in one session → appears in a second session/emulator within ~1s (document how you verified, or verify with `fake_cloud_firestore` if no device).
- [ ] Offline persistence on; `SyncStatus` reflects pending/offline.
- [ ] `NutritionCalculator` has zero Flutter/Firebase imports.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
