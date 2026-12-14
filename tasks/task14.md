# Task 14 — Unit tests

## Goal
Prove the **nutritional calculation logic is accurate** and the data/AI/network layers behave correctly. Pure unit tests, fast, deterministic.

## Test files (`test/unit/...`, mirror `lib/` structure) + helpers in `test/helpers/` (builders/fixtures, e.g. `buildMeal()`, `buildProfile()`, fake clock)

### 1. `nutrition_calculator_test.dart` (most important — be exhaustive)
- `sum` of empty / single / many; `scale` by 0, 0.5, 1, 2.5; `perServing` with servings = 1 and > 1, servings = 0 → throws/ValidationException.
- `caloriesFromMacros` known values (e.g. 10p/20c/5f = 40+80+45 = 165); `isCaloriesConsistent` inside/outside tolerance.
- `macroPercentages`: sums to 100 (±0.01), all-zero → zeros (no NaN), single-macro.
- `goalProgress`: under, exactly at, over goal, goal = 0 handled.
- `dailyTotals`, `weeklySeries` (missing days zero-filled, ordering, timezone/day boundary at 23:59 vs 00:00 using `dayKey`), `averagePerDay`.
- `healthScore` deterministic ranges 1–10, monotonic behaviour (more sugar ⇒ not higher score).
- `bmr/tdee/suggestCalorieGoal`: verify with hand-computed Mifflin-St Jeor values for male and female examples (write the calculation in a comment).
- Floating-point: use `closeTo(value, 0.001)`.

### 2. Models
- `toMap/fromMap` round trip for every model; missing/null fields use defaults; Timestamp ↔ DateTime; `copyWith`; equality.

### 3. Repositories (with `fake_cloud_firestore` + `firebase_auth_mocks`)
- Meals: add → watch emits; update; delete; range query returns only requested days; user isolation (user A can't see B's meals).
- Profile save/load; `deleteAllUserData` removes subcollections; recipes save/remove.

### 4. Networking
- Interceptors with `http_mock_adapter`: `ApiKeyInterceptor` adds key; `LoggingInterceptor` **redacts** key; `RetryInterceptor` retries on 503 then succeeds, gives up after 3, doesn't retry POST/4xx (except 429 with Retry-After); `CacheInterceptor` second call served from cache, `noCache` bypass; `ErrorMappingInterceptor` maps 401/404/429/500/timeout/no-connection to the right `AppException`.
- API mappers: USDA and Open Food Facts fixture JSON → expected `NutritionInfo` (including missing nutrients, sodium g→mg).

### 5. AI layer
- Prompt builders include restrictions/allergies/schema and few-shot (string `contains` checks).
- `AiResponseValidator`: valid JSON; markdown-fenced JSON; malformed → `ParseException`; negative numbers rejected; inconsistent calories corrected; **restriction guard** removes violating recipes and triggers exactly one re-prompt (mock `AiService`/model with mocktail).
- `GeminiAiService` with a mocked model client: success, timeout, rate-limit mapping, cache hit.

### 6. Controllers (ProviderContainer with overrides + mocktail)
- `LogMealController`: idle → analyzing → review → saving → saved; AI failure → error state; stale response ignored; quantity edit recomputes totals; manual fallback.
- `DiscoverController`, `RecipeController`: debounce/cancel, partial results, error mapping.
- `ProfileFormState.validate()` boundaries.

## Commands
`flutter test --coverage` → generate `coverage/lcov.info`; target **≥ 85 % on `nutrition_calculator.dart`** and **≥ 70 % overall for `domain/` + `data/`** (exclude generated/firebase_options).

## Acceptance Criteria
- [ ] All unit tests green and deterministic (no real network, no real Firebase, no real time).
- [ ] Coverage targets met; report numbers in PROGRESS.md.
- [ ] Any bug found while testing is fixed in `lib/` and noted.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
