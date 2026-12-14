# Test plan and decisions

## Usability script
1. Complete onboarding and set a vegan, nut-free profile.
2. Log “oatmeal with banana and honey” and edit a quantity.
3. Find a healthier alternative to potato chips.
4. Generate and save a customized recipe.
5. Change theme and navigate with a 2.0 text scale.

Measure task completion, median time, errors, taps to goal, perceived clarity, and restriction confidence.

## Decision table

| Decision | Rationale |
|---|---|
| Bottom NavigationBar under 600 dp; NavigationRail at wider widths | Keeps primary navigation thumb-reachable and uses expanded layouts efficiently |
| Stateful shell branches | Preserves scroll/state per branch |
| Green seed theme | Communicates health without using alarm colors for primary actions |
| Semantic macro colors | Protein, carbohydrate, fat, fiber, sugar, sodium and calories remain visually distinct |
| 48 dp minimum targets | Supports motor accessibility and WCAG-style touch targets |
| 16 dp card radius | Consistent depth while retaining a friendly Material 3 appearance |
| Source badges on nutrition items | Makes AI estimates distinct from USDA/Open Food Facts values |
| General guidance disclaimer | Clearly separates AI output from medical advice |
