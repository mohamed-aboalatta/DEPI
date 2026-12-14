# NutriVision

NutriVision is a fully local Flutter dietary assistant. User sessions, profiles,
meal history, and saved recipes are stored on the device with SharedPreferences.
There is no Firebase or cloud synchronization.

## Features
- AI meal analysis and recipe/discovery prompts
- USDA and Open Food Facts nutrition lookup
- Responsive Material 3 dashboard and history
- Local authentication session
- Local profile and meal persistence
- Unit and widget tests

## Architecture

```mermaid
flowchart LR
  UI[Presentation] --> Controllers[Riverpod]
  Controllers --> Domain[Models and repositories]
  Domain --> Local[SharedPreferences]
  Domain --> Dio[Dio APIs]
  Domain --> AI[Gemini or fake AI]
```

The app uses `lib/features/<feature>/{data,domain,presentation}` and
`lib/core/...` for shared configuration, networking, widgets, theme, and routing.

## Run

```powershell
flutter pub get
flutter run --dart-define=USE_FAKE_AI=true
```

Optional Gemini fallback:

```powershell
flutter run --dart-define=USE_FAKE_AI=false --dart-define=GEMINI_API_KEY=your_key
```

## Verify

```powershell
dart format .
flutter analyze
flutter test
flutter build apk --debug
```
