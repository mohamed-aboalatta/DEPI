# Task 1 — Project bootstrap & dependencies

## Goal
Create a clean, compiling Flutter project with the final folder structure, dependencies, lints and runtime configuration.

## Steps
1. If there is no `pubspec.yaml` in the workspace root, run:
   `flutter create . --project-name nutrivision --org com.nutrivision --platforms=android,ios`
   (If a Flutter project already exists, reuse it.)
2. Add dependencies with `flutter pub add` (let pub resolve latest compatible versions):
   - runtime: `flutter_riverpod`, `go_router`, `dio`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_ai`, `fl_chart`, `intl`, `equatable`, `uuid`, `shared_preferences`, `connectivity_plus`
   - dev: `mocktail`, `fake_cloud_firestore`, `firebase_auth_mocks`, `http_mock_adapter`, `flutter_lints`
3. Create this structure (empty files with a short comment are fine for now):
   ```
   lib/
     main.dart
     app.dart
     core/{config,constants,theme,network,errors,utils,widgets,router}/
     features/
       auth/{data,domain,presentation}/
       profile/{data,domain,presentation}/
       meals/{data,domain,presentation}/
       nutrition/{data,domain,presentation}/
       ai/{data,domain,presentation}/
       recipes/{data,domain,presentation}/
       discover/{data,domain,presentation}/
       dashboard/{data,domain,presentation}/
       settings/{data,domain,presentation}/
   test/{unit,widget,helpers}/
   docs/design/
   ```
4. `analysis_options.yaml`: include `flutter_lints` + enable `prefer_const_constructors`, `prefer_const_literals_to_create_immutables`, `require_trailing_commas`, `avoid_print`, `always_declare_return_types`, `unawaited_futures`.
5. `lib/core/config/app_config.dart`: read compile-time values only:
   `USDA_API_KEY`, `USE_FAKE_AI` (bool, default false), `GEMINI_API_KEY` (optional fallback), `AI_MODEL` (default `gemini-2.5-flash`).
   Expose them as a const class. No secrets in source.
6. `main.dart` / `app.dart`: `ProviderScope` + `MaterialApp.router` placeholder showing "NutriVision" (real router comes in task3).
7. Create `SETUP.md` (how to run: `flutter run --dart-define=USDA_API_KEY=xxx --dart-define=USE_FAKE_AI=true`) and a `.gitignore` check (make sure `google-services.json`, `GoogleService-Info.plist`, `.env` handling is documented — these are not secrets per se but never commit API keys).

## Acceptance Criteria
- [ ] `flutter pub get`, `flutter analyze` → zero issues; app launches showing placeholder.
- [ ] Folder structure exactly as above.
- [ ] `AppConfig` uses `String.fromEnvironment`; no key literals anywhere.
- [ ] `SETUP.md` exists. `PROGRESS.md` updated.
