# Task 2 — Design thinking docs & design system

## Goal
Apply a real **design thinking process** (Empathize → Define → Ideate → Prototype → Test) and turn it into a reusable Material 3 design system.

## Part A — Documentation (`docs/design/`)
1. `01_empathize_personas.md` — 3 user personas, each with: name, age, context, goals, pain points, dietary restrictions, tech comfort, a quote. Suggested:
   - **Sara (21)**, busy student, lactose intolerant, eats on the go, wants quick logging.
   - **Ahmed (47)**, type-2 diabetes, wants sugar/carb awareness and safe alternatives to favorite snacks.
   - **Mona (29)**, vegan fitness enthusiast, wants high-protein recipes and macro tracking.
2. `02_define_problem_statements.md` — "How might we…" statements + key user needs + success metrics (time to log a meal < 20s, etc.).
3. `03_ideate_user_journeys.md` — one journey map per persona (stages, actions, emotions, opportunities). Include information architecture (screen map) as a Mermaid diagram.
4. `04_prototype_wireframes.md` — ASCII/Mermaid low-fi wireframes for: Welcome/Onboarding, Auth, Dashboard, Log Meal (input + AI result), History grid, Meal detail, Recipes (form + results + detail), Discover (snack alternatives), Settings. Show **phone** and **tablet** layout notes (columns, nav rail).
5. `05_test_plan_and_decisions.md` — usability test script (5 tasks), what to measure, and a table of design decisions with rationale (navigation pattern, color-coded macros, accessibility choices).

## Part B — Design system code (`lib/core/theme`, `lib/core/widgets`)
1. `app_theme.dart`: Material 3, green seed color, light + dark `ThemeData`, consistent `CardTheme`, `InputDecorationTheme`, `NavigationBarTheme`, `FilledButtonTheme`, rounded 16dp shapes, readable typography scale.
2. `app_colors.dart`: semantic colors for macros — protein, carbs, fat, fiber, sugar, sodium, calories — plus meal-type colors (breakfast/lunch/dinner/snack) and health-score gradient (red→amber→green). Must pass contrast in both themes.
3. `app_spacing.dart` / `breakpoints.dart`: spacing constants (4/8/12/16/24/32) and breakpoints (compact < 600, medium 600–1024, expanded ≥ 1024) + a `context.screenSize` extension.
4. Reusable widgets in `core/widgets/`: `AppCard`, `SectionHeader`, `LoadingView` (skeleton/shimmer-like without extra package), `ErrorView(message, onRetry)`, `EmptyState(icon, title, subtitle, action)`, `MacroChip`, `HealthScoreBadge`, `AiDisclaimer` ("General guidance, not medical advice"), `ResponsiveCenter` (max content width 1100).
5. A temporary `design_gallery` debug screen (only in debug mode) rendering all components in light/dark.

## Acceptance Criteria
- [ ] All 5 docs exist, are specific (not generic filler) and consistent with the app summary.
- [ ] Theme supports light/dark; all reusable widgets built, `const`-friendly, documented.
- [ ] Gallery screen shows no overflow at 360px width and at 2.0 text scale.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
