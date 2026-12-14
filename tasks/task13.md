# Task 13 — Settings, polish, accessibility & responsiveness

## Goal
Complete the app: settings, global error handling, connectivity/sync UX, accessibility and responsive QA across all screens.

## Settings (`features/settings/presentation/settings_screen.dart`)
- Profile summary card → Edit profile (reuses task7 widgets) + edit goals & restrictions.
- Appearance: theme mode (System / Light / Dark) persisted in profile + `shared_preferences` for instant boot.
- Units: metric / imperial display toggle (display-only conversion helpers in `core/utils`, storage always metric).
- Data: **Export my data** (copy JSON to clipboard), **Clear meal history** (confirm), **Delete account** (re-auth if required, delete Firestore data via `ProfileRepository.deleteAllUserData`, then auth user).
- Account: guest → "Create account" (links anonymous to email, keeps data), Sign out.
- About: version, **AI & health disclaimer**, data sources credits (USDA FoodData Central, Open Food Facts — include required attribution text).

## Cross-cutting
1. **Global error handling**: `FlutterError.onError`, `PlatformDispatcher.instance.onError`, friendly fallback `ErrorWidget.builder` in release; a central `AppException → user message` mapper used by every SnackBar/ErrorView.
2. **Connectivity**: `connectivity_plus` provider + top `MaterialBanner` "You're offline — changes will sync later"; AI/network-dependent buttons show a clear disabled reason when offline.
3. **Sync indicator** unified widget used on Dashboard & History.
4. **Consistency pass**: every list/async screen has loading / error+retry / empty states from `core/widgets`; no raw exception text visible; consistent paddings via tokens; page transitions; no hardcoded colors or magic numbers.
5. **Accessibility**: `Semantics` labels for charts/cards/icons-only buttons, minimum 48×48 tap targets, contrast ≥ 4.5:1 (both themes), logical focus order, supports text scale up to 2.0, `MediaQuery.disableAnimations` respected.
6. **RTL-safe layouts**: use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start/end` everywhere so Arabic can be added later without layout bugs (verify by forcing `Directionality.rtl` in the debug gallery).
7. **Responsive QA** at widths 360, 412, 600, 840, 1024, 1440 for every screen: no overflow, nav switches correctly, content centered with max width.

## Acceptance Criteria
- [ ] All settings work and persist; delete account leaves no Firestore data.
- [ ] Offline banner appears/disappears correctly; app stays usable offline for browsing history & logging manually.
- [ ] Zero `RenderFlex overflow` errors in the responsive pass (list what you checked in PROGRESS.md).
- [ ] RTL forced test shows no broken layouts.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
