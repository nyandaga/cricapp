# Prototype progress

Branch: `prototype/clickable-mvp`. Updated after every step.

| Step | Status |
|---|---|
| 1. Scaffold app with routing | done |
| 2. Models, repositories, fakes, seed data, business rules + tests | done (28 tests passing) |
| 3. Auth + player shell: Home, Grounds, Ground detail | done |
| 4. Booking flow, My bookings, cancel, review, widget test | done |
| 5. Teams, Playing XI, Preferences, Profile | done |
| 6. Owner mode screens | done (49 tests passing) |
| 7. Polish, analyze, tests, debug APK, README, push, PR | done except push and PR (see below) |

## Notes / problems
- Environment: Flutter 3.50.1. `gh` CLI is not installed, so the PR cannot be opened automatically (see step 7).

## Final status (2026-12-21)

- `flutter analyze`: no issues.
- `flutter test`: 49 tests pass (domain rules, seed data, widget flows for booking, cancel/review, teams/profile, owner mode, cross-mode sync).
- `flutter build apk --debug`: succeeds (`app/build/app/outputs/flutter-apk/app-debug.apk`).
- All routes in brief section 7 are real screens (no placeholders left).
- `app/README.md` explains how to run it and lists the demo logins.
- **Push failed:** `git push -u origin prototype/clickable-mvp` stopped with `could not read Username for 'https://github.com'`: this machine has no GitHub credentials configured for HTTPS. All work is committed locally on `prototype/clickable-mvp`. Run the push from a signed-in shell.
- **Pull request not opened:** the GitHub CLI (`gh`) is not installed on this machine. After the push, open a PR from `prototype/clickable-mvp` into `develop` titled "Clickable MVP prototype" (suggested body: the summary in `app/README.md` plus the numbers above). Do not merge until reviewed.

## Team features (2026-12-28)

Branch: `prototype/nandu-lovable-features`. Spec: `team-features-spec.md`.

| Phase | Status |
|---|---|
| 1. Team and squad | done |
| 2. Matches and availability | done |
| 3. Team sheet | done |
| 4. Match fees | done |
| 5. Team grounds | done |

- `flutter analyze`: no issues. `flutter test`: 69 tests pass. `flutter build apk --debug`: succeeds.
- Tried on Emu_Pixel_6a: each phase's main path. The emulator has no WhatsApp or
  UPI app, so WhatsApp links opened in the browser and "Pay" showed the copy
  fallback. Still to check on a real phone: handover to WhatsApp and a UPI app.
  Directions opened Google Maps.

## Player page (2026-12-28)

Spec: `player-page-spec.md`. Done: player details and photo, Home as player page
(Overview, Stats, Records), team logo and colours, match figures.

- `flutter analyze`: no issues. `flutter test`: 78 tests pass. Debug APK builds.
- Tried on Emu_Pixel_6a: photo from gallery, age, primary team, logo upload
  (colour picked from it), batting figures reaching Stats and Records. Not tried
  there: camera capture, bowling entry (covered by widget test).

## Ball-by-ball scoring (2026-12-28)

Spec: `scoring-spec.md`. Done: setup, scorer, Summary / Scorecard / Commentary,
result and player figures.

- `flutter analyze`: no issues. `flutter test`: 87 tests pass, including a full
  one-over match. Debug APK builds.
- Tried on Emu_Pixel_6a: setup, choosing players, runs, wide, no ball, a wicket
  and the three tabs mid-innings. The second innings and result are covered by
  the widget test, not tried on the emulator.

## Ball editing, shot areas and saving (2026-12-28)

- Edit or remove any ball of the current over; optional ground tap that adds to
  the commentary; all data saved to a file, with Reset demo data in Profile.
- `flutter analyze`: no issues. `flutter test`: 96 tests pass.
- Tried on Emu_Pixel_6a: placing a shot, changing a four to a six, and the
  match surviving a force-stop. Photos surviving a restart were not tried.
- Tried on the Pixel 6a (2026-12-28): editing a ball, surviving a force-stop,
  a wicket, the second innings, the result and the player's Stats.
- Found there: a finished match could not be corrected. Fixed with **Correct
  score**; **Done** now opens the result. 97 tests pass.
- Test on the phone, not the emulator (this computer runs out of memory).
