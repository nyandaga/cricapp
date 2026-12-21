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
