# CricNation app (clickable prototype)

Flutter prototype of the CricNation MVP: players and captains find and book
cricket grounds in Hyderabad, and ground owners manage sessions and bookings.
Everything runs on **dummy data kept on the phone** (no backend, no network, no
API keys). It is also the starting skeleton of the real app.

- Spec: `docs/prototype/prototype-brief.md`
- Deviations from the brief: `docs/prototype/DEVIATIONS.md`
- Build log: `docs/prototype/PROGRESS.md`

## Run it

Requirements: Flutter (stable, built with 3.50.1) and an Android device or
emulator.

```bash
cd app
flutter pub get
flutter run                 # pick your Android device/emulator
```

Other commands:

```bash
flutter analyze             # no issues expected
flutter test                # unit + widget tests
flutter build apk --debug   # build/app/outputs/flutter-apk/app-debug.apk
```

App id `com.cricnation.app`, app name `CricNation`.

## Demo logins

| What | How |
|---|---|
| Player (captain Ravi Kumar) | Any 10-digit number, e.g. `9876543210` |
| Ground owner (Srinivas Rao, Greenfield Cricket Ground) | Phone `9000000002` |
| OTP | Always `123456` (anything else shows "Incorrect OTP") |

You can also switch between the two sides without logging out:
**Profile → Demo tools → Switch to Owner mode**, and
**My ground → Switch to Player mode**.

## Things to try

- **Book a ground**: Grounds → Greenfield → Book a session → pick a date and
  session → add-ons → checkout → Pay. In the payment sheet, turn on
  *Simulate failure (Prototype)* to see the error and retry state.
- **Same booking, other side**: after booking, switch to Owner mode. The
  booking is in the dashboard alerts and the bookings list.
- **Block a session**: Owner → Calendar → tap a free session → Block. Switch to
  Player mode: that session now shows "Unavailable" (and so does Full day,
  because it overlaps).
- **Cancel with refund preview**: Bookings → upcoming booking → Cancel.
  More than 48 h before start refunds 100% of session + add-ons, 24–48 h 50%,
  under 24 h nothing. The platform fee is never refunded.
- **Playing XI**: Teams → Gachibowli Gladiators → Edit. Drag to reorder, toggle
  captain (C) and keeper (WK). Saving needs exactly 11 starters, one captain,
  one keeper and at most 4 substitutes.
- **Offline booking**: Owner → Dashboard → Add offline booking (no platform
  fee, no commission).

- **Player page** (Home): tap the pencil to add a photo, age and primary team.
  For typed-in stats, open Gladiators → Matches → *Manikonda Royals* → Match figures → Add.
  Spec: `docs/prototype/player-page-spec.md`.
- **Scoring**: Gladiators → Matches → *Jubilee Hills Warriors* → **Start scoring**.
  Spec: `docs/prototype/scoring-spec.md`.
- **Teams**: Gladiators → Matches → *Jubilee Hills Warriors*: set
  availability, **Pick XI**, **Send to group**, **Collect match fee**.
- **Join a team**: Teams → Join with code → `MIYA24`.
- **Fees**: Gladiators → Fees → **Pay** opens a UPI app (demo IDs end `@demo`,
  so no real payment can go through).

Changes are saved on the phone and survive a restart; **Profile → Reset demo
data** goes back to the sample data. Sample dates are generated relative to the
day the data was first saved, so reset if the upcoming matches have passed.

## Architecture

```
lib/
  main.dart, app.dart          ProviderScope, MaterialApp.router
  core/
    config/business_config.dart  fee, commission, refund tiers, windows (dummy, [VALIDATE])
    router/app_router.dart       go_router, StatefulShellRoute per side, auth redirect
    theme/ utils/ widgets/       theme, ₹ and date helpers, shared widgets
  data/
    models/                      plain immutable classes (money is integer paise)
    repositories/                abstract interfaces only
    fake/                        in-memory Fake* repositories + seed_data.dart
    local/                       saving the store to a JSON file on the phone
  domain/                        pure Dart rules: availability, pricing, commission,
                                 refunds, owner and player stats (all unit-tested)
  providers/                     Riverpod: repositories, data, session, booking draft, actions
  features/                      auth, home, grounds, booking, teams, profile, owner, shell
test/                            domain + data unit tests, widget flow tests
```

Rules of the road:

- Screens read **providers**; providers read **repository interfaces**.
  `providers/repository_providers.dart` is the only place that knows about the
  fake data layer, so moving to Supabase means adding `data/supabase/` and
  changing that one file.
- Writes go through `providers/actions_provider.dart`, which bumps a revision
  counter so every provider refetches (this keeps the player and owner views of
  a booking in sync).
- Business numbers (₹49 platform fee, 6% commission, 14-day window, 10-minute
  payment hold, refund tiers) are named constants in
  `core/config/business_config.dart`.
- State management is Riverpod `Notifier` / `FutureProvider` (no code
  generation). Models are plain Dart classes (no freezed, no build_runner).

## Team features

Join codes, matches, availability, per-match XI, match fees and team grounds are
described in `docs/prototype/team-features-spec.md`. WhatsApp, UPI and maps open
in other apps through `url_launcher`.

## Not in the prototype

Backend, real invitations, real payments (Razorpay is simulated), real OTP, real maps (a
placeholder panel is shown), scoring, stats, streaming, social, tournaments,
store and the admin portal.
