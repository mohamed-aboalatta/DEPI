# Task 10 — Dashboard & nutrition charts

## Goal
A responsive dashboard that visualizes today's and this week's nutrition with **fl_chart**, laid out with `GridView`/`Stack`, driven by real-time providers.

## Providers (`features/dashboard/`)
- `todayMealsProvider`, `todayTotalsProvider` (via `NutritionCalculator.dailyTotals`), `weeklyTotalsProvider` (last 7 days, zero-filled), `streakProvider` (consecutive days with ≥ 1 meal), `macroPercentagesProvider`. All derived from the meals stream — no duplicated Firestore listeners.

## Dashboard screen
1. **Hero card (Stack)**: greeting by time of day + name, **calorie progress ring** (PieChart/custom) with consumed / goal / remaining in the center, streak badge top-right, subtle gradient background.
2. **Macro donut** (PieChart): protein/carbs/fat % of calories with legend + grams vs goal progress bars.
3. **Weekly calories BarChart**: 7 bars, dashed goal line (`ExtraLinesData`), today highlighted, tooltips, over-goal bars use a warning color.
4. **Nutrient trend LineChart**: `SegmentedButton` toggles fiber / sugar / sodium, 7-day series, smooth curve, touch tooltip.
5. **Today's meals strip**: horizontal list of compact meal cards → tap opens detail; "Log meal" CTA if empty.
6. **AI daily insight card**: one call per day (cache in `users/{uid}/insights/{dayKey}`; show cached instantly, refresh button with rate-limit), skeleton while loading, `AiDisclaimer`.
7. Layout: cards placed in a responsive `GridView`/`Wrap` — 1 column (<600), 2 columns (600–1100), 3 columns (≥1100); wrap in `ResponsiveCenter`.

## Quality requirements
- Charts wrapped in `Semantics` with a text summary (e.g., "Calories this week: Mon 1850 … goal 2000").
- Colors from `AppColors` (not hardcoded), readable in dark mode.
- Smooth `AnimatedSwitcher`/chart animations; no jank when meals stream updates.
- Handles zero data (empty charts show friendly placeholders, no NaN/Infinity from division by zero).

## Acceptance Criteria
- [ ] Logging a meal updates ring, donut and weekly bar immediately (no manual refresh).
- [ ] Layout adapts at 600 and 1100 px; no overflow at 360 px / 2.0 text scale.
- [ ] Numbers on screen match `NutritionCalculator` outputs exactly (rounding only at display).
- [ ] Insight is cached per day; re-opening the app doesn't re-call AI.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
