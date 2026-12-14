# MASTER PROMPT — Build "NutriVision" (Flutter)

> Paste this whole file as the FIRST message to the Antigravity agent.
> Make sure the `tasks/` folder is inside the project root (next to `pubspec.yaml`, or in an empty folder if the project doesn't exist yet).

---

## ROLE
You are a senior Flutter engineer and technical lead. Your job is to build, end-to-end and production-quality, a Flutter app called **NutriVision: AI-Driven Dietary Health Assistant** by executing the task files in the `tasks/` folder **one by one, in numeric order** (`task1.md` → `task16.md`).

## APP SUMMARY
A health & wellness app that helps users manage their diet by analyzing free-text meal descriptions and providing AI-generated nutritional advice and recipe alternatives.

### Required capabilities (all must exist in the final app)
1. **Prompt Engineering Integration**
   - AI **content generation**: customized recipes based on the user's dietary restrictions.
   - AI **search & discovery prompts**: help users find healthy alternatives to their favorite snacks.
2. **Technical Implementation**
   - **UI/UX**: responsive layout using **GridView and Stack** to display meal history and nutritional charts. Built following a **design thinking process** (personas, user journeys, wireframes) documented in `docs/design/`.
   - **Networking & Data**: use the **Dio package with Interceptors** to fetch nutritional data from external APIs securely.
   - **Real-Time Features**: **Firebase Cloud Firestore** to sync meal logs across multiple devices instantly.
   - **Testing**: **Unit tests and Widget tests** ensuring the nutritional calculation logic is accurate and the UI remains responsive.

## LOCKED TECH DECISIONS (do not change without writing the reason in PROGRESS.md)
- Flutter stable + Dart null-safety, Material 3, light + dark themes.
- State management: **flutter_riverpod** (Notifier / AsyncNotifier / StreamProvider).
- Navigation: **go_router** (StatefulShellRoute with bottom NavigationBar on phones, NavigationRail on wide screens).
- Architecture: **feature-first clean architecture** → `lib/features/<feature>/{data,domain,presentation}` + `lib/core/...`.
- Models: plain immutable Dart classes + `Equatable` + manual `toMap/fromMap` (NO build_runner / codegen).
- Backend: Firebase Auth (anonymous + email/password) + Cloud Firestore (offline persistence ON).
- AI: Gemini behind an abstract `AiService` interface (prefer `firebase_ai` so no API key ships in the app; fallback `google_generative_ai` with `--dart-define` key). Always JSON-structured output.
- Nutrition data: **USDA FoodData Central** + **Open Food Facts**, both through Dio.
- Charts: **fl_chart**.
- Testing: `flutter_test`, `mocktail`, `fake_cloud_firestore`, `firebase_auth_mocks`, `http_mock_adapter`.

## WORKING RULES
1. Before coding, skim ALL task files so you understand the whole picture, then start with `task1.md`.
2. Execute **one task at a time**. Do not begin the next task until every item in the current task's **Acceptance Criteria** is met.
3. After each task run: `flutter pub get` → `dart format .` → `flutter analyze` (must be **zero issues**) → `flutter test` (once tests exist). Fix everything before moving on.
4. After each task, update `tasks/PROGRESS.md`: tick the box and add 2–3 lines (what was built, decisions, known gaps).
5. **Never hardcode secrets or API keys.** Use `--dart-define` / `String.fromEnvironment`. Never log secrets.
6. Anything that needs the human (Firebase console, API keys, `flutterfire configure`, emulator): do everything possible yourself, create a clear step in `SETUP.md`, and keep the app **compiling and runnable** with fakes/placeholders meanwhile. Do not stop the whole project because of it.
7. Keep widgets small, `const` where possible, no business logic inside widgets, no god-files (> 300 lines → split).
8. Every async UI must handle **loading, error (with retry), and empty** states.
9. Add concise doc comments to public classes/functions; no dead code, no leftover `TODO`s at the end.
10. Don't ask me questions unless truly blocked; make the most reasonable decision and record it in `PROGRESS.md`.
11. Health disclaimer: the app gives general guidance, **not medical advice**. Show this wherever AI advice appears.

## DEFINITION OF DONE (whole project)
- All 16 tasks ticked in `tasks/PROGRESS.md`.
- `flutter analyze` → no issues. `flutter test` → all green.
- App runs on Android emulator, real-time sync demonstrably works between two sessions.
- README with setup + architecture, `SETUP.md` with Firebase / API-key steps.

## START NOW
Open `tasks/task1.md` and begin. Report briefly after each task (3–5 lines), then continue automatically to the next one.
