# Task 11 — AI recipe generator

## Goal
**AI content generation**: customized recipes that respect the user's dietary restrictions and allergies, with saving/favorites and one-tap logging.

## Recipes screen (`features/recipes/presentation/`)
1. Tabs: **Generate** | **Saved**.
2. **Generate form**:
   - Ingredients on hand (chip input, optional), cuisine dropdown (Any, Mediterranean, Egyptian, Asian, Mexican, Italian, Indian…), meal type, max total time slider (10–90 min), servings stepper, max calories per serving (optional).
   - A read-only **"Applied from your profile"** chip row showing restrictions + allergies (tap → quick session-level override with warning text; never silently drop allergies).
   - "Generate 3 recipes" button → skeleton cards while loading; cancel supported.
3. **Results**: list/grid of `RecipeCard`s (title, time, kcal/serving, macro chips, tags, ✓ "Fits your diet" badge). Responsive: 1 column phone, 2 columns tablet.
4. **`RecipeDetailScreen`**: Stack hero header, servings scaler (ingredient quantities + nutrition scale live via `NutritionCalculator.scale`), ingredients checklist, numbered steps with optional per-step timer, nutrition per serving, `AiDisclaimer`.
   - **Save/Unsave** to Firestore favorites (real-time synced).
   - **"Cook & log as meal"** → creates a `Meal` (type chosen, servings eaten) via `MealRepository`.
   - Share as text (copy to clipboard is enough, no extra packages).
5. **Entry from a logged meal** (task9 detail screen): pre-fills the form to generate **"recipe alternatives"** to that meal (healthier / compliant), passing the meal description as context.
6. **Saved tab**: stream from `RecipeRepository.watchSaved`, search filter, swipe to remove with undo.

## Logic
- `RecipeController` (AsyncNotifier) calls `AiService.generateRecipes`; results go through the restriction guard (task6). If fewer than 3 survive, show what exists + "Generate more".
- Prevent duplicate requests while loading; debounce rapid taps; surface `RateLimitException` with a friendly message.

## Acceptance Criteria
- [ ] A vegan + nut-free profile never receives a recipe containing animal products or nuts (verified with fake responses that deliberately violate).
- [ ] Servings scaler changes ingredients and nutrition correctly.
- [ ] Saved recipes appear instantly on a second device.
- [ ] "Cook & log" creates a meal visible on Dashboard.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
