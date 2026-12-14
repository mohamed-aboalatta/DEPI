# Task 7 — Onboarding & dietary profile

## Goal
First-run experience that collects dietary restrictions, allergies and goals, then saves the profile to Firestore. The same form is reused later in Settings.

## Screens (`features/profile/presentation/`)
1. `OnboardingScreen` — a stepper (PageView + progress indicator, Back/Next, resumable):
   - **Step 1 — About you**: display name, optional age, sex, height, weight, activity level.
   - **Step 2 — Dietary restrictions**: `FilterChip` grid for every `DietaryRestriction` (with short description) + "None".
   - **Step 3 — Allergies**: free-text input that creates removable chips (normalize lowercase, dedupe), common-allergen quick-add chips (peanuts, tree nuts, shellfish, eggs, soy, sesame, fish, milk).
   - **Step 4 — Goals**: calorie goal with **"Suggest for me"** button using `NutritionCalculator.suggestCalorieGoal` (Mifflin-St Jeor × activity); macro split sliders (protein/carbs/fat % summing to 100 → grams derived); manual override allowed.
   - **Step 5 — Summary** with edit shortcuts and the **AI disclaimer**; "Finish" saves the profile.
2. Validation: name required, age 10–100, height 100–250 cm, weight 25–300 kg, calories 1000–6000, macro % sum = 100. Inline error messages; Next disabled when invalid.
3. `ProfileController` (AsyncNotifier) + `ProfileFormState` (immutable) with unit-testable `validate()`.
4. Router: after Finish → `/dashboard`. Profile gate from task3 now uses the real profile stream.
5. `EditProfileScreen` reuses the same step widgets as single scrollable sections (accessible from Settings later).

## UX requirements
- Responsive: single column on phones; on width ≥ 900 center the card (max 640) with illustration area on the side.
- Keyboard: correct `TextInputType`, `textInputAction`, scroll-into-view on focus, no overflow with keyboard open.
- Remember draft in memory when navigating back between steps.

## Acceptance Criteria
- [ ] New user completes onboarding in < 60 s; document saved at `users/{uid}`.
- [ ] Restrictions/allergies persist and are re-loaded on a second device.
- [ ] All validations enforced; no overflow at 360 px and 2.0 text scale.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
