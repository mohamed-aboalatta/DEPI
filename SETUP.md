# NutriVision setup

## Local run

No Firebase project or Firebase console setup is required.

```powershell
flutter pub get
flutter run --dart-define=USE_FAKE_AI=true
```

## Optional Gemini key

```powershell
flutter run ^
  --dart-define=USE_FAKE_AI=false ^
  --dart-define=GEMINI_API_KEY=your_key ^
  --dart-define=AI_MODEL=gemini-2.5-flash
```

Keys must be supplied through `--dart-define`. Do not place keys in source files.

## USDA nutrition key

```powershell
flutter run --dart-define=USE_FAKE_AI=true --dart-define=USDA_API_KEY=your_key
```

## Local data

All persisted data uses SharedPreferences on this device. It includes the local
authentication session, profile, meals, and saved recipes. Clearing app data
removes all NutriVision data.
