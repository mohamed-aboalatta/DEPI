# Task 8 — Log meal (AI analysis) feature

## Goal
The core feature: user types a meal description → AI analyzes it (optionally grounded with real nutrition data) → user reviews/edits → saves to Firestore.

## Flow & UI (`features/meals/presentation/log_meal_screen.dart`)
1. **Input**: multi-line field with hint like *"2 scrambled eggs, 1 slice of whole-wheat toast with butter, a banana"*; `SegmentedButton` for `MealType` (auto-suggest by current time); date/time chip (default now, editable, no future dates); "Recent meals" horizontal chips for quick re-log.
2. **Analyze** button (disabled if < 3 chars) → shows a skeleton loading state with cancel option.
3. **Grounding step** (inside the controller, not UI): for each AI item, try `NutritionLookupRepository` (USDA / OFF); if a confident match exists, replace AI numbers scaled by quantity and mark `source` = usda/openFoodFacts; otherwise keep `aiEstimate`. Run lookups in parallel with a 6 s overall budget; failures never block the flow.
4. **Review card**:
   - Total calories (large) + macro `MacroChip`s + `HealthScoreBadge`.
   - Editable list of `FoodItem`s: change quantity (stepper/text), remove item, **add item manually**; totals recompute instantly via `NutritionCalculator`.
   - Source badge per item ("AI estimate" / "USDA" / "Open Food Facts").
   - AI advice card + `AiDisclaimer`; warning banner if the AI returned `restriction_violation` flags.
5. **Save** → `MealRepository.addMeal` → success SnackBar with **Undo** → navigate to Dashboard.
6. **Fallbacks**: if AI fails/offline → show friendly error + "Enter manually" form (name, quantity, nutrition fields) so the user can still log; if saving offline → saved locally and synced later (show pending indicator).

## State (`LogMealController` — Notifier)
States: `idle → analyzing → review(analysis, editableItems) → saving → saved | error`. Pure transitions, unit-testable with fake AI/lookup/repo. Guard against double-submit and stale responses (cancel token / request id).

## Acceptance Criteria
- [ ] Logging "2 eggs and toast" ends with a saved meal visible in Firestore and instantly on a second session.
- [ ] Editing quantities updates totals correctly (matches `NutritionCalculator`).
- [ ] Manual fallback works with AI disabled; no crash on no-network.
- [ ] Works with `USE_FAKE_AI=true`.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
