# Task 5 — Dio networking layer with interceptors & nutrition APIs

## Goal
Fetch nutritional data from external APIs **securely** using **Dio + Interceptors**.

## Core (`lib/core/network/`)
1. `DioFactory.create({baseUrl, interceptors})`: `connectTimeout 10s`, `receiveTimeout 15s`, `sendTimeout 10s`, JSON headers, `validateStatus` default, **HTTPS only** (assert baseUrl scheme).
2. Interceptors (each in its own file, each unit-testable):
   - `ApiKeyInterceptor` — injects the key from `AppConfig` as query param/header; never logs it; skips if key empty (falls back to `DEMO_KEY` for USDA in debug only).
   - `LoggingInterceptor` — **debug mode only**, logs method/path/status/duration, **redacts** `api_key`, `Authorization`, and any `key=` values; never logs bodies above 2 KB.
   - `RetryInterceptor` — retries idempotent GETs on timeout / connection error / 5xx / 429, max 3 attempts, exponential backoff with jitter, honors `Retry-After`.
   - `CacheInterceptor` — in-memory GET cache with TTL (10 min), keyed by URL+query, bypass via `extra: {'noCache': true}`.
   - `ErrorMappingInterceptor` — converts `DioException` → typed `AppException` (below) so no Dio types leak out of the data layer.
3. `lib/core/errors/app_exception.dart` — sealed class hierarchy with a user-friendly `message` and optional `cause`:
   `NetworkException`, `RequestTimeoutException`, `ServerException(statusCode)`, `UnauthorizedException`, `RateLimitException(retryAfter)`, `NotFoundException`, `ParseException`, `AiException`, `ValidationException`, `UnknownException`.

## Nutrition APIs (`features/nutrition/data/`)
- `NutritionApiService` (abstract): `searchFoods(String query, {int limit})` → `List<FoodSearchResult>`; `getFoodDetails(String id)` → `FoodItem`.
- `UsdaFoodDataService` — base `https://api.nal.usda.gov/fdc/v1`, endpoints `/foods/search` and `/food/{fdcId}`; map nutrient numbers (energy 208, protein 203, fat 204, carbs 205, fiber 291, sugar 269, sodium 307) to `NutritionInfo` **per 100 g**; handle missing nutrients as 0.
- `OpenFoodFactsService` — base `https://world.openfoodfacts.org`, search products by name (`/cgi/search.pl?search_simple=1&json=1&search_terms=...&page_size=...`) and by barcode (`/api/v2/product/{barcode}`); map `nutriments` (`energy-kcal_100g`, `proteins_100g`, `carbohydrates_100g`, `fat_100g`, `fiber_100g`, `sugars_100g`, `sodium_100g` → mg); include `nutriscore_grade`, brand, image url.
- `NutritionLookupRepository`: tries USDA first for generic foods, Open Food Facts for packaged snacks/brands, merges & de-duplicates, returns results with `source`. Catches `AppException` and degrades gracefully (one API down ≠ failure).
- DTO → domain mapping in separate mapper classes (pure functions, easy to test). Defensive parsing (nulls, strings-as-numbers) → throw `ParseException` only if the payload is unusable.
- Riverpod providers: `dioProvider`s per API, `nutritionLookupRepositoryProvider`. Allow override with fakes in tests.

## Acceptance Criteria
- [ ] No Dio/HTTP types referenced outside `data/` layers and `core/network`.
- [ ] Interceptor order documented in code: ApiKey → Cache → Retry → Logging → ErrorMapping.
- [ ] API keys never appear in logs (verify with a test log capture, or documented manual check).
- [ ] Searching "apple" and "potato chips" returns mapped `FoodItem`s (verify live if network allowed, otherwise via `http_mock_adapter` fixtures stored in `test/fixtures/`).
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
