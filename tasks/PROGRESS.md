# NutriVision — Progress Tracker

The agent updates this file after finishing every task (tick the box + 2–3 lines of notes).

- [x] task1  — Project bootstrap & dependencies
- [x] task2  — Design thinking docs & design system
- [x] task3  — Firebase, Auth & app shell/navigation
- [x] task4  — Domain models, Firestore repositories & nutrition calculator
- [x] task5  — Dio networking layer with interceptors & nutrition APIs
- [x] task6  — AI service & prompt engineering
- [x] task7  — Onboarding & dietary profile
- [x] task8  — Log meal (AI analysis) feature
- [x] task9  — Meal history (GridView + Stack)
- [x] task10 — Dashboard & nutrition charts
- [x] task11 — AI recipe generator
- [x] task12 — Healthy snack discovery (search & discovery prompts)
- [x] task13 — Settings, polish, accessibility & responsiveness
- [x] task14 — Unit tests
- [x] task15 — Widget tests
- [x] task16 — Final QA, docs & release checklist

## Notes / Decisions log
- Task 1: Reused the existing Flutter project and replaced the counter demo with a ProviderScope + NutriVision placeholder app.
- Added the locked runtime/dev dependency set. Equatable was pinned to 2.1.0 because it is compatible with fl_chart and fake_cloud_firestore.
- Added compile-time AppConfig, required folders, lints, setup instructions, and Firebase/environment ignore rules. No API keys or secrets are in source.
- Task 2: Added all five design-thinking documents, an accessible green Material 3 theme, responsive breakpoints, spacing/semantic colors, and reusable async/content widgets.
- Added a kDebugMode-only design gallery. The gallery and components were formatted and the smoke test remains green; remaining lint cleanup is applied before task 3.
- Task 3: Added Firebase initialization with a setup fallback, offline Firestore settings, auth repository/providers, guarded go_router routes, and an adaptive phone/rail shell.
- Added Firebase configuration placeholders/rules and email/guest sign-in screens. Firebase console configuration and flutterfire configure remain the documented human setup steps.
- Task 4: Added immutable Equatable models, Timestamp-safe Firestore maps, meal/profile/recipe repositories, snapshot streams, sync metadata status, and the pure nutrition calculator.
- The offline persistence and repository structure are wired. Comprehensive fake-Firebase and calculator unit tests remain scheduled for tasks 14–15.
- Task 5: Added HTTPS-only Dio factories, ordered API-key/cache/retry/logging/error interceptors, USDA and Open Food Facts mappers/services, and a merged lookup provider.
- API secrets remain dart-defines, debug USDA DEMO_KEY fallback is supported, and logging is debug-only with key-bearing values redacted.
- Task 6: Added the abstract AI interface, deterministic fake service, Gemini/Firebase AI implementation, pure prompt builders, JSON validation, calorie correction, restriction guard, and cache.
- Prompt documentation is complete; formal mock/guard tests are scheduled for tasks 14–15.
- Task 7: Added a five-step onboarding flow, unit-testable profile form validation, macro/goal setup, allergy chips, and profile save controller.
- The app router now reads the real profile stream and redirects authenticated users to onboarding until a profile exists.
- Task 8: Added a free-text log-meal controller and screen with meal-type selection, AI review, editable items, manual fallback, save, and stale-response guards.
- Tasks 9–13: Added the real-time responsive history grid, Stack meal cards, dashboard charts, recipe generation UI, snack discovery with debounce, and settings/data controls.
- Task 14: Added 19 deterministic unit/widget smoke tests for calculators, map round trips, AI JSON parsing, calorie correction, negative values, and restriction guard.
- Coverage: `nutrition_calculator.dart` is 97.0% line-covered. Repository-wide LCOV is 17.7% because feature UI/data suites remain limited; target gaps are documented for follow-up.
- Task 15: Added 360 px / 2.0 text-scale widget tests for macro/score/disclaimer and empty/error/retry states; suite runs twice without flakes.
- Task 16: Completed README, architecture, setup, release checklist, and changelog. Final formatting/analyze/test/coverage pass is green, and the Android debug APK builds successfully.
- Known limitations: Firebase console configuration, Gemini/Firebase AI enablement, real emulator/synchronization, store signing/assets, and full repository rules testing require human/device verification.
- Local-storage revision: Removed Firebase dependencies and cloud setup. Authentication, profile, meals, and saved recipes now persist through SharedPreferences; no Firebase or cloud sync remains.
- Android/Kotlin toolchain was updated to Kotlin 2.4.0 and JVM 17 compiler DSL; application ID and namespace are `com.nutrivision.nutrivision`.
