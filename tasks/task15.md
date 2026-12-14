# Task 15 — Widget tests

## Goal
Ensure the **UI remains responsive and correct** across screen sizes, states and user interactions. Tests live in `test/widget/...` with shared helpers in `test/helpers/pump_app.dart`.

## Helpers
- `pumpApp(tester, widget, {overrides, size, textScale, locale, themeMode})` wrapping `ProviderScope(overrides)` + `MaterialApp` with the real theme.
- `setSurface(tester, Size)` utility for phone (360×800), tablet (840×1180), desktop (1440×900).
- Fakes: `FakeAiService`, `FakeMealRepository` (in-memory stream), `FakeNutritionLookup`, fake auth.

## Test suites
1. **Design system widgets**: `MacroChip`, `HealthScoreBadge` (color by score), `EmptyState`, `ErrorView` (retry callback fires), `AiDisclaimer` present.
2. **MealCard** (`Stack`): renders description, calories, meal-type chip, score badge; long description is ellipsized; tap triggers callback; semantics label contains calories; **no overflow at 2.0 text scale**.
3. **History grid**: with N meals shows N cards; **column count = 2 / 3 / 4 / 5** at widths 360 / 700 / 1000 / 1300; empty state when no meals with CTA; loading skeleton; error + retry; filter chip reduces visible cards; delete → Undo SnackBar restores.
4. **Log meal screen**: Analyze disabled for < 3 chars; tapping Analyze shows loading then review card (fake AI); editing a quantity updates totals text; remove item updates totals; Save calls repository once; AI failure shows error and manual-entry fallback; double-tap Save saves once.
5. **Dashboard**: ring text shows consumed/goal/remaining from provider data; adding a meal to the fake repo updates the UI after `pump`; charts render with zero data without exceptions; 1 / 2 / 3 column layout at widths 360 / 800 / 1200.
6. **Onboarding**: Next disabled until required fields valid; selecting restrictions toggles chips; "Suggest for me" fills calorie goal; summary shows chosen values; finishing calls `saveProfile` with expected `UserProfile`.
7. **Recipes & Discover**: generate shows 3 recipe cards; vegan/nut-free profile never displays violating recipe (fake returns a violating one → hidden); servings scaler updates numbers; Discover debounce (use `fakeAsync`/`pump(Duration)`) issues one request for rapid typing; comparison bars show correct % text.
8. **App shell/navigation**: `NavigationBar` below 600 px, `NavigationRail` at ≥ 600 px; selecting tabs keeps state; unauthenticated redirects to welcome; no-profile redirects to onboarding.
9. **Settings**: theme toggle changes `ThemeMode`; delete account requires confirmation dialog.
10. **Responsiveness sweep**: parameterized test iterating the main screens × widths [360, 600, 1024, 1440] × text scales [1.0, 2.0] asserting `tester.takeException()` is null.
11. *(Optional but recommended)* 3 golden tests (MealCard light/dark, Dashboard hero) with `matchesGoldenFile`, committed under `test/goldens/`.

## Acceptance Criteria
- [ ] `flutter test` fully green (unit + widget); no flaky tests (run twice).
- [ ] Responsiveness sweep passes for all listed sizes.
- [ ] Tests use fakes/overrides only — no network, no Firebase init.
- [ ] Report test count + coverage in PROGRESS.md.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
