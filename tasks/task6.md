# Task 6 — AI service & prompt engineering

## Goal
Implement the AI layer: **content generation** (meal analysis + recipes) and **search & discovery** (healthy snack alternatives) with well-engineered, validated, structured prompts.

## Architecture (`features/ai/`)
- `AiService` (abstract, `domain/`):
  - `Future<MealAnalysis> analyzeMeal({required String description, required UserProfile profile, MealType? type, List<FoodItem> groundingData})`
  - `Future<List<Recipe>> generateRecipes(RecipeRequest request, UserProfile profile)`
  - `Future<List<SnackAlternative>> findHealthyAlternatives({required String snack, FoodItem? snackData, required UserProfile profile})`
  - `Future<String> dailyInsight({required List<Meal> recentMeals, required UserProfile profile})`
- `GeminiAiService` (data/) using `firebase_ai` (Gemini Developer API) — **no API key in the app**. If `firebase_ai` can't be used, fall back to `google_generative_ai` with `AppConfig.geminiApiKey`.
- `FakeAiService` — deterministic realistic data for dev/tests/offline demo, enabled with `USE_FAKE_AI=true`.
- Providers pick implementation from `AppConfig`.

## Prompt engineering (`features/ai/prompts/`) — one file per prompt, pure string builders
Apply and document these techniques: **role prompting, explicit constraints, structured JSON output (responseMimeType `application/json` + `responseSchema`), few-shot example, grounding with real data, negative constraints, low temperature (0.2–0.4) for analysis / higher (0.7) for creative recipes, output-length limits.**
1. `system_prompt.dart` — registered dietitian assistant persona; rules: respond ONLY with JSON matching schema; never give medical diagnosis; **strictly respect allergies & dietary restrictions**; use metric units; estimate when unsure and set `confidence`; reply in the user's app language.
2. `analyze_meal_prompt.dart` — input: free-text meal, profile (restrictions, goals), optional USDA grounding values. Output schema: `items[] {name, quantity, unit, calories, proteinG, carbsG, fatG, fiberG, sugarG, sodiumMg, confidence}`, `healthScore (1-10)`, `advice (≤ 60 words, actionable, kind)`, `flags[] (e.g. high_sugar, restriction_violation)`. Include 1 few-shot example.
3. `recipe_prompt.dart` — **customized recipes based on dietary restrictions**: input = ingredients on hand, cuisine, meal type, max minutes, servings, calorie cap, restrictions, allergies. Output exactly N recipes with ingredients (qty+unit), steps, times, per-serving nutrition, tags. Constraint: no forbidden ingredient (list injected from `DietaryRestriction` keywords).
4. `alternatives_prompt.dart` — **search & discovery**: "act as a food-discovery engine": given a favorite snack (+ real nutrition data if found), return 5 healthier, restriction-compliant alternatives, each with `whyBetter`, nutrition, `calorieDelta`/`sugarDelta`/`sodiumDelta` vs original, `whereToFind` or `prepTip`, plus 1 "closest in taste" flag.
5. `insight_prompt.dart` — 2 sentences max, based on last 7 days.
6. `docs/prompts.md` — document each prompt: purpose, inputs, schema, technique used, rationale, example output.

## Safety & validation (`ai_response_validator.dart`)
- Parse JSON defensively (strip markdown fences if present); throw `AiException(ParseException)` on failure.
- Numeric sanity: no negatives, calories ≤ 5000/item, use `NutritionCalculator.isCaloriesConsistent`; if inconsistent → recompute calories from macros or lower `confidence`.
- **Restriction guard**: scan recipe ingredients / alternatives names against forbidden keywords of the user's restrictions & allergies. On violation → re-prompt **once** with explicit feedback ("You included X which violates Y"); if still violating → drop that item; if all dropped → `AiException`.
- Timeout 30 s; one retry on transient failure; map quota/rate-limit errors to `RateLimitException`.
- Cache identical requests (same hash of prompt inputs) in memory for the session to save quota.

## Acceptance Criteria
- [ ] All four methods work with `FakeAiService`; and with real Gemini when Firebase AI is configured (document the one-time console step in `SETUP.md`).
- [ ] Prompts are pure functions with no hidden state; JSON schemas defined in code.
- [ ] Restriction guard blocks a deliberately violating fake response (add a quick temp check; formal tests in task14).
- [ ] `docs/prompts.md` complete.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
