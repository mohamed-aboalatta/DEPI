# Task 9 — Meal history (GridView + Stack)

## Goal
Display meal history in a **responsive `GridView`** where each card is composed with a **`Stack`**, updating in real time from Firestore.

## History screen (`features/meals/presentation/history_screen.dart`)
1. **Date strip** (horizontal, last 30 days, today selected by default) + meal-type `FilterChip`s (All/Breakfast/Lunch/Dinner/Snack) + a "calendar" button for picking any date; a summary line "N meals · X kcal".
2. **Grid** — `GridView.builder`:
   - `LayoutBuilder` → `crossAxisCount`: 2 (<600), 3 (600–900), 4 (900–1200), 5 (≥1200); `childAspectRatio` ≈ 0.85; spacing from design tokens; bottom padding for the FAB.
   - Data from `watchMealsInRange` (real-time). Pagination: load 30, "Load more" on scroll end.
3. **`MealCard`** built with **`Stack`** (layers, bottom → top):
   1. Background: gradient by meal-type color (no photos needed).
   2. Large faint meal-type icon watermark (`Positioned`, low opacity).
   3. Top-left: meal-type chip. Top-right: `HealthScoreBadge`.
   4. Bottom overlay (gradient scrim): description (2 lines, ellipsis), time, big calories, tiny 3-segment macro bar (P/C/F proportions).
   - `InkWell` ripple, `Hero` tag to detail, `Semantics` label reading the whole card.
   - Long-press / overflow menu: Delete (with confirm + **Undo** SnackBar), Duplicate to today.
4. **Sync indicator** (from `SyncStatus`) in the app bar: synced ✓ / syncing… / offline.
5. **Empty/Error/Loading**: illustrated empty state with "Log your first meal" CTA; skeleton grid while loading; retry on error.

## Meal detail (`meal_detail_screen.dart`)
- Hero header (Stack: gradient + title + score), full nutrition table (7 nutrients with %Daily Value vs goals), item list with source badges, AI advice + disclaimer, timestamps.
- Actions: Edit (reuse review editor from task8), Delete, **"Healthier alternative"** → opens Discover prefilled with the main item, **"Recipe alternative"** → opens Recipes prefilled from this meal.

## Acceptance Criteria
- [ ] Add/delete a meal on device A → grid on device B updates without refresh.
- [ ] Grid column count changes correctly at the breakpoints; no overflow at 2.0 text scale.
- [ ] Card uses `Stack` with at least 4 layers; `Hero` animation works.
- [ ] Undo restores a deleted meal.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
