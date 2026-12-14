# Task 12 — Healthy snack discovery (search & discovery prompts)

## Goal
Help users find **healthy alternatives to their favorite snacks** by combining real nutrition data (Dio APIs) with an AI search & discovery prompt.

## Discover screen (`features/discover/presentation/`)
1. **Search bar**: "What's your favorite snack?" — debounce 500 ms, min 2 chars, clear button, submit on enter. Under it: **popular snack chips** (potato chips, chocolate bar, cookies, ice cream, soda, popcorn, candy, fries) and **recent searches** (stored in `shared_preferences`, max 8, clearable).
2. **Pipeline** (`DiscoverController`, AsyncNotifier, cancels stale requests):
   1. `NutritionLookupRepository.searchFoods(query)` → pick best match (prefer Open Food Facts for packaged snacks) → `originalSnack: FoodItem?` with real numbers (per 100 g). If nothing found, continue with AI-only mode and show an "Estimated" badge.
   2. `AiService.findHealthyAlternatives(snack, snackData, profile)` (restriction-aware, restriction guard applied).
   3. Compute comparison deltas locally with `NutritionCalculator` (don't trust AI deltas blindly; AI deltas are only used if local calc impossible).
3. **Results UI**:
   - Header card: the original snack with nutrition (calories, sugar, sodium, fat) and a "Why swap?" one-liner.
   - Alternatives list/grid (`GridView`: 1 col phone, 2 tablet, 3 desktop). Each card built with `Stack`: rank/“Closest to the original taste” ribbon, name, `whyBetter`, **comparison bars** (original vs alternative for calories/sugar/sodium with % saved), `whereToFind`/`prepTip`, ✓ "Fits your diet".
   - Actions per alternative: **Favorite** (Firestore `favoriteAlternatives`, real-time), **Log as snack** (creates a meal prefilled), **Share/copy**.
4. States: initial (suggestions), loading skeleton, results, empty ("no alternatives found – try another snack"), error with retry; offline → show cached last results + banner.
5. Entry point from Meal detail (task9): opens Discover with the meal's main item pre-searched.

## Acceptance Criteria
- [ ] Searching "potato chips" shows real per-100 g data from the API (or mock fixtures when offline) **and** 3–5 alternatives that all comply with the profile.
- [ ] Comparison bars use locally computed deltas and are correct (%, never NaN).
- [ ] Debounce prevents request spam; stale responses never overwrite newer ones.
- [ ] Favorites sync across devices in real time.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
