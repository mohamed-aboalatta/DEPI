# Task 3 — Firebase, Auth & app shell/navigation

## Goal
Connect Firebase, implement authentication, and build the navigation shell with route guards.

## Steps
1. **Firebase setup**
   - Try `flutterfire configure` (needs Firebase CLI). If it cannot be run in this environment, create `lib/firebase_options.dart` with a clearly-marked placeholder that throws a friendly `UnsupportedError` explaining the steps, and document the exact commands in `SETUP.md` (create project, enable Auth: Anonymous + Email/Password, create Firestore, run flutterfire configure).
   - `main.dart`: `WidgetsFlutterBinding.ensureInitialized()` → `Firebase.initializeApp` inside try/catch → if init fails show a **SetupRequiredScreen** (instructions) instead of crashing.
   - Firestore: persistence enabled (`Settings(persistenceEnabled: true, cacheSizeBytes: CACHE_SIZE_UNLIMITED)`).
2. **Auth feature** (`features/auth`)
   - `AuthRepository` (abstract) + `FirebaseAuthRepository`: `authStateChanges`, `signInAnonymously`, `signUpWithEmail`, `signInWithEmail`, `linkAnonymousToEmail`, `signOut`, `sendPasswordReset`.
   - Map `FirebaseAuthException` codes → friendly `AppException` messages.
   - Providers: `authRepositoryProvider`, `authStateProvider` (StreamProvider<User?>), `currentUidProvider`.
   - Screens: `WelcomeScreen` (3-page intro, "Get started" / "Continue as guest"), `SignInScreen`, `SignUpScreen` with form validation, password visibility toggle, loading state, error banner.
3. **Router** (`core/router/app_router.dart`) with go_router + `refreshListenable` bound to auth/profile state:
   - Unauthenticated → `/welcome`.
   - Authenticated but no profile → `/onboarding` (placeholder route now; real in task7).
   - Authenticated + profile → shell.
   - `StatefulShellRoute.indexedStack` branches: `/dashboard`, `/history`, `/recipes`, `/discover`, plus `/settings` and a center "Log meal" action (FAB on phone, extended button on rail) → `/log`.
   - `AdaptiveScaffold`: `NavigationBar` when width < 600, `NavigationRail` when ≥ 600.
   - Every branch currently renders a titled placeholder screen.
4. **Firestore security rules** — create `firestore.rules`:
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{uid} {
         allow read, write: if request.auth != null && request.auth.uid == uid;
         match /{document=**} {
           allow read, write: if request.auth != null && request.auth.uid == uid;
         }
       }
     }
   }
   ```
   plus `firestore.indexes.json` (empty for now) and `firebase.json` referencing them.

## Acceptance Criteria
- [ ] App starts: with Firebase configured → welcome/auth flow works (guest + email); without it → SetupRequiredScreen (no crash).
- [ ] Redirect logic works for all 3 states; deep links respect guards.
- [ ] Nav switches NavigationBar ↔ NavigationRail at 600px; branch state preserved.
- [ ] Rules file created; `SETUP.md` has exact Firebase steps.
- [ ] `flutter analyze` clean; `PROGRESS.md` updated.
