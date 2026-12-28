# CricNation – Technical Guide

Status: v0.2 · 2026-12-28 · Audience: developers working on the CricNation app
Related: [Functional Guide](functional-guide.md) · [Architecture (HTML)](architecture.html) · [Prototype brief](../prototype/prototype-brief.md) · [Data model](../first_week_research/03-data-model.md)

> **Where we are:** the app is at the **clickable prototype** stage. All data is fake and stays on the phone. This guide describes both the prototype and the target (Phase 1) setup. Sections marked **(Target)** describe what we build next, not what exists today.

---

## 1. Tech stack

| Layer | Prototype (now) | Target (Phase 1 MVP) |
|---|---|---|
| Mobile app (players + owners) | Flutter, Material 3 | Same |
| Navigation | `go_router` | Same |
| State management | `flutter_riverpod` (Notifier / AsyncNotifier) | Same |
| Data | Fake repositories with seed data, saved to a JSON file | Supabase (Postgres, Auth, Storage, Realtime, Edge Functions) |
| Auth | Fake phone + OTP (`123456`) | Supabase phone OTP (SMS provider, e.g. MSG91) |
| Payments | Simulated payment sheet | Razorpay (UPI, cards) + Razorpay Route for owner payouts |
| Push / messaging | No push. Messages are pre-filled and opened in WhatsApp (`url_launcher`) | Firebase Cloud Messaging; SMS/WhatsApp via MSG91 / Gupshup / Twilio |
| Maps | Placeholder panel; directions open the phone's maps app | Google Maps Platform (`google_maps_flutter`) |
| Local storage | None | Drift (SQLite) for offline cache and, later, offline scoring |
| Admin portal | Not built | Flutter web (internal, authenticated) |
| CI/CD | None | GitHub Actions + Codemagic or Fastlane |

Why these choices: see `docs/first_week_research/04-tech-stack-flutter.md`.

## 2. Repository layout

```
cricapp/
  app/        Flutter app for players and ground owners (owner mode lives in the same app)
  portal/     (Target) Flutter web admin portal
  supabase/   (Target) migrations, seed SQL, edge functions, RLS policies
  docs/
    first_week_research/   research and decisions
    prototype/             prototype brief + deviations log
    guides/                this guide, functional guide, architecture, user guides
```

## 3. Developer setup

### 3.1 Install
1. **Flutter SDK** (stable channel). Check with `flutter --version`.
2. **Android Studio** with the **Flutter** and **Dart** plugins.
3. Android SDK + an emulator (Pixel-class image, API 34+), or a real phone with USB debugging enabled.
4. Run `flutter doctor` and fix anything red (Android licences: `flutter doctor --android-licenses`).
5. Git, with your name and email configured.

### 3.2 Run the app
```bash
cd app
flutter pub get
flutter run            # pick the emulator or phone
```
In Android Studio: **File → Open → `cricapp/app`**, choose a device in the toolbar, press **Run**.

### 3.3 Demo logins (prototype)
| Phone | OTP | Lands as |
|---|---|---|
| any 10 digits | `123456` | Player / captain "Ravi Kumar" |
| `9000000002` | `123456` | Ground owner "Srinivas Rao" (Owner mode) |

### 3.4 Everyday commands
| Command | What it does |
|---|---|
| `flutter analyze` | Static analysis; must report no issues before a commit |
| `dart format lib test` | Formats code |
| `flutter test` | Runs unit and widget tests |
| `flutter build apk --debug` | Builds a debug APK (`build/app/outputs/flutter-apk/`) to share with testers |
| `flutter clean && flutter pub get` | Fixes most "weird build" problems |

## 4. App structure

Feature-first layout with a shared core and a data layer behind interfaces:

```
lib/
  main.dart, app.dart
  core/        router, theme, config (business constants), utils, shared widgets
  data/
    models/         immutable data classes
    repositories/   abstract interfaces (Ground, Booking, Team, Fixture, Fee, Player, Scoring, Preference, Payout)
    fake/           in-memory implementations + seed_data.dart
    local/          saves the fake store to a JSON file
    supabase/       (Target) Supabase implementations
  domain/      pure business rules: availability, pricing, refunds, owner stats,
               fixtures, fees, team rules, team sheet, team messages, links,
               player stats, logo colours, ball-by-ball scoring
  providers/   Riverpod providers (repositories, session, app mode, booking draft)
  features/<feature>/screens|widgets
```

### 4.1 Layering rules
```
Screen (widget)  →  Riverpod provider / controller  →  Repository interface  →  Fake | Supabase implementation
                                    ↘ domain rules (pure Dart)
```
- Widgets **never** import from `data/fake/` or `data/supabase/`.
- The only place that picks an implementation is `providers/repository_providers.dart`. Switching from fake to Supabase is a one-line change per repository there.
- Business rules live in `domain/` as pure functions with no Flutter imports, so they are easy to unit-test and to mirror on the server.

### 4.2 State management conventions (Riverpod)
- One provider per repository: `final groundRepositoryProvider = Provider<GroundRepository>((ref) => FakeGroundRepository(ref.read(seedDataProvider)));`
- Read-only server data: `FutureProvider` / `FutureProvider.family` (e.g. `groundProvider(groundId)`).
- Writes go through `appActionsProvider` (`providers/actions_provider.dart`), never straight to a repository from a widget.
- Cross-screen state: `bookingDraftProvider` (`Notifier<BookingDraft>`) holds ground, date, session, ball type, add-ons and team while the user moves through the booking screens.
- `AppActions` bumps `dataRevisionProvider` after each mutation so the data providers refresh.
- Pictures are chosen with `image_picker` through `imagePickerProvider`, and a logo's colour is read by `logoColourProvider` (override both in tests). Only the file path is kept.
- A scored match stores only its events (`MatchScoring`); `domain/scoring.dart` replays them into the score, so undo is removing events. `AppActions.saveScoring` writes the result and player figures when the match finishes.
- `AppActions` writes the whole store to disk after every change (`data/local/store_codec.dart`). A new model or field must be added there, or it is lost on restart; bump `_version` if old files can no longer be read. Tests run without storage.
- Links to other apps go through `linkOpenerProvider` (override it in tests); `core/widgets/open_link.dart` copies the text to the clipboard if nothing can open it.
- Always render all three `AsyncValue` states: loading, error (with retry), data.

### 4.3 Navigation conventions (go_router)
- All paths and names live in `core/router/app_router.dart` as constants; never hard-code a path string in a widget.
- Two `StatefulShellRoute.indexedStack` shells: player (Home, Grounds, Bookings, Teams, Profile) and owner (Dashboard, Calendar, Bookings, Payouts, Ground).
- An auth `redirect` sends signed-out users to `/login`, and sends owners to `/owner` after login.
- Pass IDs in the path (`/grounds/:groundId`), never whole objects.
- The full route table is in the [prototype brief, section 7](../prototype/prototype-brief.md#7-routes-and-navigation-map).

### 4.4 Models and money
- Field names follow `03-data-model.md` in camelCase (`price_paise` → `pricePaise`).
- **Money is always integer paise.** Format only in the UI with `formatPaise()` (`650000` → `₹6,500`). Never use `double` for money.
- Dates: store `DateTime` in UTC in data; show local time (Asia/Kolkata) in the UI. Session times are local wall-clock times for the ground.
- IDs are strings (UUIDs in the target; readable IDs like `g_greenfield` in seed data).

### 4.5 Business constants
All tunable numbers live in `core/config/business_config.dart`: platform fee (₹49), commission (6% app, 0% offline), refund tiers (48 h / 24 h), booking window (14 days), payment hold (10 min). These are **dummy values to be validated** (see `06-commission-model-review.md`). In the target they move to a server-side config table.

### 4.6 Theming and UI
- Colours (`core/theme/app_theme.dart`): pitch green `#135C30` (primary, main buttons), dark green `#0B2E1A` (headers), cream `#FAF5EB` (background), sand `#F1E5CC` (highlights), red `#C9302D` (warnings, money owed, destructive actions).
- Use theme values (`Theme.of(context).colorScheme`, `textTheme`); no hard-coded colours or font sizes in screens.
- 8-pt spacing grid. Reusable pieces go in `core/widgets/`.
- Every list has an empty state; every network-backed screen has loading and error states.

## 5. Coding conventions

- Follow `flutter_lints`; `flutter analyze` must be clean.
- File names `snake_case.dart`; one public widget per file; screens end in `Screen`, controllers in `Controller`.
- Prefer `const` constructors; keep widgets small (extract when a `build` method exceeds ~80 lines).
- No business logic in widgets. Put it in `domain/` or a controller.
- No secrets in the repository. Keys come from `--dart-define` / `--dart-define-from-file` (Target), and that file is git-ignored.
- User-facing strings are in English for now; keep them in one place per feature so we can add Telugu/Hindi later with `flutter_localizations`.

## 6. Testing

| Type | Where | What |
|---|---|---|
| Unit | `test/domain/`, `test/data/` | Availability (Full day overlaps Morning/Afternoon, blocked sessions, past sessions), pricing (weekday/weekend, add-ons, fee), commission (app vs offline), refund tiers, fixtures, fees, team sheet, seed data |
| Widget | `test/widget/` | Login and browse, booking flow, my bookings, owner mode, team squad, matches, fees and grounds |
| (Target) Integration | `integration_test/` | Same flows against a local Supabase |
| (Target) Database | `supabase/tests/` | Double-booking exclusion constraint, RLS policies (pgTAP) |

Rule: any change to a business rule needs a unit test in the same commit.

## 7. Git workflow

- `main` is always runnable. Work on branches: `feature/<short-name>`, `fix/<short-name>`, `prototype/<name>`.
- Small commits with clear messages in the imperative ("Add session picker", "Fix refund rounding").
- Before pushing: `dart format`, `flutter analyze`, `flutter test`.
- Merge to `main` via pull request with at least a self-review; describe what changed and how to test it.

## 8. Moving from prototype to real backend (Target)

1. **Supabase project** in an India region; local development with the Supabase CLI (`supabase start`).
2. **Schema**: write migrations in `supabase/migrations/` from `03-data-model.md`. Keep the double-booking guard in the database:
   ```sql
   ALTER TABLE booking ADD CONSTRAINT booking_no_overlap
     EXCLUDE USING gist (ground_id WITH =, slot_range WITH &&)
     WHERE (status IN ('pending_payment','confirmed'));
   ```
   (needs `CREATE EXTENSION btree_gist;`)
3. **Row-level security** on every table: players see their own bookings and public ground data; owners see their own grounds' bookings; admins via a service role only on the server.
4. **Edge Functions** for anything involving money or trust:
   - `create-booking`: checks availability and price on the server, inserts a `pending_payment` booking (the constraint rejects clashes), creates a Razorpay order, returns the order id.
   - `razorpay-webhook`: verifies the signature, marks payment `paid` and booking `confirmed`, sends notifications.
   - `cancel-booking`: applies the refund policy on the server and calls the Razorpay refund API.
   - `expire-pending` (scheduled): moves unpaid `pending_payment` bookings to `expired` after ~10 minutes.
5. **Never trust prices from the app.** The app shows a price; the server recalculates it.
6. Add `data/supabase/*Repository` classes implementing the same interfaces, then switch the providers.
7. **Notifications**: store FCM tokens in `user_device`; send booking confirmations, reminders (24 h and 2 h before), and owner new-booking alerts.
8. **Payouts**: Razorpay Route linked accounts per owner (KYC in ops onboarding); weekly payout records in `payout`.

## 9. Security and privacy checklist

- Phone numbers are stored on team members so captains can message them, but the app never displays another player's number; owners see contact details only for confirmed bookings of their own ground.
- All writes that change money or availability go through Edge Functions, not direct table writes from the app.
- Razorpay webhook signature verified; idempotent handling (same event twice must not double-confirm).
- No API keys, keystore files, or `.env` files committed.
- Audit log for owner/admin changes to prices and bookings.
- Medical, Laws of Cricket (MCC) and DLS features have legal constraints; see `01-mvp-scope.md` section 7.

## 10. Build and release (Target)

- Android: release keystore stored outside the repo; `flutter build appbundle --release`; Play Console internal testing track first.
- Version in `pubspec.yaml` (`1.0.0+1`): bump the build number for every store upload.
- Flavours later: `dev` (local Supabase), `staging`, `prod` via `--dart-define=ENV=...`.

## 11. Troubleshooting

| Problem | Fix |
|---|---|
| Gradle build fails after updating Flutter | `flutter clean`, `flutter pub get`, then rebuild; check Android Studio's JDK setting (use the bundled JDK) |
| Device not shown | `flutter devices`; on a phone, re-enable USB debugging and accept the RSA prompt |
| `flutter analyze` warnings about unused imports | Remove them; the bar is zero issues |
| Data "disappeared" | Data is in `cricnation.json` in the app's documents folder. Reset demo data, uninstalling or clearing storage removes it; an unreadable or older-version file falls back to the sample data |
| Booking shows as unavailable | Check for an overlapping booking (Full day blocks Morning and Afternoon) or a blocked session in Owner mode |

## 12. Glossary

See the glossary in the [Functional Guide](functional-guide.md#2-glossary).
