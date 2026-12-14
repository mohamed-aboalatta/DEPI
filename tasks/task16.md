# Task 16 — Final QA, docs & release checklist

## Goal
Make the project clean, documented, verifiable and ready to hand over.

## Steps
1. **Full verification**: `flutter clean && flutter pub get && dart format --set-exit-if-changed . && flutter analyze && flutter test --coverage` → all must pass. Run `flutter build apk --debug` (and `--release` if signing allows) to confirm it builds.
2. **Manual end-to-end script** (run on emulator/device or document what was simulated):
   1. Fresh install → Welcome → Continue as guest → Onboarding (vegetarian + peanut allergy) → Dashboard.
   2. Log "oatmeal with banana and honey" → review → save → Dashboard updates.
   3. History grid shows the meal; open detail; delete + Undo.
   4. Recipes: generate 3 → none contain meat/peanuts → save one → "Cook & log".
   5. Discover: search "potato chips" → real data + compliant alternatives → favorite one.
   6. Turn airplane mode on → log a meal manually → turn off → verify sync to a second session.
   7. Second device/session: confirm meals, recipes, favorites appear in real time.
   8. Switch theme, rotate screen, resize window (tablet/desktop) → no overflow.
3. **Cleanup**: remove unused code/files/assets/imports, no `print`, no leftover `TODO/FIXME`, no commented-out code, remove debug-only gallery from release builds (guard with `kDebugMode`), consistent naming, files < 300 lines.
4. **Security review**: no secrets in repo (grep for `AIza`, `api_key=`, tokens), `firestore.rules` tested with at least these cases (unauthenticated denied, other user denied, owner allowed) — document how (emulator) or via rules unit test file; HTTPS-only networking; logs redacted; release builds have logging disabled.
5. **Documentation**
   - `README.md`: overview, features list mapped to the original requirements (Prompt Engineering, UI/UX GridView+Stack, Dio+Interceptors, Firestore real-time, Unit+Widget tests), screenshots section (placeholders), architecture overview with a **Mermaid diagram** (layers + data flow), folder structure, tech stack, setup steps, run/test/build commands, `--dart-define` options, troubleshooting.
   - `SETUP.md`: final, verified Firebase + Gemini (Firebase AI Logic) + USDA key instructions.
   - `docs/architecture.md`: provider graph, repositories, error-handling strategy, real-time sync design (dayKey, snapshots, offline persistence), AI pipeline (grounding → generate → validate → guard).
   - `docs/prompts.md` and `docs/design/*` verified up to date.
   - `CHANGELOG.md` with v1.0.0.
6. **Release checklist** (`docs/release_checklist.md`): app name/id/icon/splash, permissions review, versioning, Firebase App Check recommendation, Firestore indexes deployed, privacy policy & AI disclaimer text, store listing basics.
7. Final `tasks/PROGRESS.md`: all boxes ticked + short retrospective (what was built, deviations from the plan, known limitations, suggested next steps).

## Acceptance Criteria
- [ ] Verification commands all pass; build succeeds.
- [ ] README/SETUP/architecture docs are accurate and a new developer can run the app from them.
- [ ] No secrets, no TODOs, no dead code; debug gallery excluded from release.
- [ ] `PROGRESS.md` fully complete.
