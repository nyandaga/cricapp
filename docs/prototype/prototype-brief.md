# CricNation – Clickable Prototype Brief (for Claude Code)

Status: v1.0 · 2026-12-21 · Owner: Sai
Read this whole file before writing code. Also read `docs/first_week_research/` (especially `01-mvp-scope.md`, `03-data-model.md`, `04-tech-stack-flutter.md`) and `docs/guides/functional-guide.md`.

---

> Later additions: [`team-features-spec.md`](team-features-spec.md) extends this brief with team management features.

## 1. Goal

Build a **clickable Flutter prototype** of the CricNation MVP in `app/` at the repo root. Every button and list item should go somewhere and show realistic **dummy data**. It will be:

1. shown to 10+ Hyderabad captains and ground owners for feedback (Phase 0 exit criterion), and
2. kept as the **starting skeleton of the real app**. So write it properly: real navigation, real state management, a clean data layer. It is not throwaway code.

## 2. Non-goals (do NOT build)

- No backend, no network calls, no Supabase, no Firebase, no API keys.
- No real payments (Razorpay is simulated), no real OTP, no real maps (use a placeholder).
- No scoring, stats, streaming, social feed, tournaments, store (later phases).
- No admin portal.
- No iOS-specific work (it should still compile for iOS, but test on Android).

## 3. Tech decisions (fixed)

| Topic | Decision |
|---|---|
| Framework | Flutter, latest stable. Dart null-safety. Material 3. |
| Navigation | `go_router` with `StatefulShellRoute.indexedStack` for bottom navigation |
| State | `flutter_riverpod`, using `Notifier` / `AsyncNotifier` classes (no code generation) |
| Formatting | `intl` for ₹ currency and dates |
| Models | Plain immutable Dart classes with `copyWith`, `==`/`hashCode` where useful. **No freezed / build_runner** for now. |
| Lints | `flutter_lints` (default `analysis_options.yaml`) |
| Packages | Add with `flutter pub add <name>` so latest compatible versions are used. Keep the list minimal: `flutter_riverpod`, `go_router`, `intl`. Ask before adding anything else. |
| Platform | Android first. App id: `com.cricnation.app`. App name: `CricNation`. |

Create the project with:
```
flutter create --org com.cricnation --project-name cricnation --platforms android,ios app
```

## 4. Folder structure

```
app/
  lib/
    main.dart                 # ProviderScope + runApp
    app.dart                  # MaterialApp.router, theme
    core/
      router/app_router.dart  # all routes, route name constants, redirect for auth
      theme/app_theme.dart    # colours, text styles, component themes
      utils/money.dart        # formatPaise(int) -> "₹6,500"
      utils/dates.dart        # date helpers, "Sat, 27 Dec"
      widgets/                # shared widgets (PriceText, RatingStars, StatusChip, EmptyState, SectionHeader, AppPlaceholderImage)
    data/
      models/                 # one file per model (see section 8)
      repositories/           # abstract interfaces only
      fake/                   # Fake* implementations + seed_data.dart
    domain/                   # pure Dart business rules: availability, pricing, commission, refunds
    providers/                # repository providers + app-wide state (session, mode, booking draft)
    features/
      auth/  home/  grounds/  booking/  teams/  profile/  owner/
        <feature>/screens/    # one screen per file
        <feature>/widgets/    # widgets only used by this feature
  test/
    domain/                   # unit tests: pricing, availability, refund rules
    widget/                   # smoke test of the booking flow
```

Rules:
- Screens never touch `fake/` directly. They read **providers**, providers read **repository interfaces**, and a single provider wires the fake implementation. Swapping to Supabase later must only change `providers/repository_providers.dart` and add `data/supabase/`.
- Fake repositories return `Future`s with a short artificial delay (200–400 ms) so loading states are real.
- Fake repositories keep data **in memory** and are **mutable**: a booking made in the player flow must appear in "My bookings" and in Owner mode; a blocked date in Owner mode must hide that session for players. (State resets on app restart. That's fine.)
- Money is **integer paise** everywhere (`int pricePaise`). Only format at the UI edge.

## 5. Theme

- Primary: navy `#0B1F3A`. Accent / call-to-action: cricket-ball red `#C8102E`. Success / available: turf green `#2E8B57`.
- Material 3 `ColorScheme.fromSeed(seedColor: navy)` then override primary/secondary/tertiary with the colours above.
- Light theme only for the prototype.
- Images: no network images. Use a shared `AppPlaceholderImage` widget (a coloured gradient with a cricket icon and the ground name) for ground photos and team logos.

## 6. Demo accounts and login

- Login screen: phone number field (+91, 10 digits). Any valid 10-digit number continues.
- OTP screen: **`123456` logs in**. Anything else shows "Incorrect OTP" (so testers see the error state).
- Demo logic: phone `9000000002` logs in as the **ground owner** (lands in Owner mode). Any other number logs in as the **player/captain** "Ravi Kumar".
- A "Demo hint" text under the OTP field: "Prototype: use 123456".
- Profile screen has **"Switch to Owner mode"** (only visible for the owner demo user, plus always visible in a debug "Demo tools" section so testers can try both). Owner mode has **"Switch to Player mode"**.
- Logout returns to Login.

## 7. Routes and navigation map

Player shell (bottom nav: Home · Grounds · Bookings · Teams · Profile):

| Route | Screen | Navigates to |
|---|---|---|
| `/login` | LoginScreen | `/login/otp` |
| `/login/otp` | OtpScreen | `/home` or `/owner` |
| `/home` | HomeScreen | next booking → `/bookings/:id`; "Book a ground" → `/grounds`; recommended ground → `/grounds/:id`; "My team" → `/teams/:id` |
| `/grounds` | GroundListScreen (+ filter bottom sheet, list/map toggle) | `/grounds/:groundId` |
| `/grounds/:groundId` | GroundDetailScreen | "Book a session" → `/grounds/:groundId/book` |
| `/grounds/:groundId/book` | SessionPickerScreen | `/grounds/:groundId/book/addons` |
| `/grounds/:groundId/book/addons` | AddonsScreen | `/grounds/:groundId/book/checkout` |
| `/grounds/:groundId/book/checkout` | CheckoutScreen (team picker, price breakdown, payment method, fake pay) | success → `/bookings/:bookingId/confirmed`; failure → stays with error banner + retry |
| `/bookings/:bookingId/confirmed` | BookingConfirmedScreen | "View booking" → `/bookings/:id`; "Done" → `/home` |
| `/bookings` | MyBookingsScreen (tabs: Upcoming / Past / Cancelled) | `/bookings/:bookingId` |
| `/bookings/:bookingId` | BookingDetailScreen (cancel with refund preview, "Rate ground" for completed) | cancel dialog; rate → `/bookings/:bookingId/review` |
| `/bookings/:bookingId/review` | ReviewScreen (stars + comment) | back to detail |
| `/teams` | TeamListScreen | `/teams/:teamId`; "Create team" → `/teams/new` |
| `/teams/new` | CreateTeamScreen | `/teams/:teamId` |
| `/teams/:teamId` | TeamDetailScreen (members, roles, default XI) | `/teams/:teamId/xi`; "Invite player" bottom sheet |
| `/teams/:teamId/xi` | PlayingXiEditorScreen (reorder batting order, toggle captain/keeper, bench/substitutes) | save → back |
| `/profile` | ProfileScreen | `/profile/preferences`; Switch to Owner mode → `/owner`; Logout |
| `/profile/preferences` | PreferencesScreen | save → back |

Owner shell (bottom nav: Dashboard · Calendar · Bookings · Payouts · Ground):

| Route | Screen | Navigates to |
|---|---|---|
| `/owner` | OwnerDashboardScreen (today's sessions, this week's revenue, occupancy %, new-booking alerts) | booking → `/owner/bookings/:id`; "Add offline booking" → `/owner/bookings/new` |
| `/owner/calendar` | OwnerCalendarScreen (week strip, sessions per day coloured: free green / booked blue / blocked grey) | tap free session → block it or add offline booking; tap blocked → unblock; tap booked → `/owner/bookings/:id` |
| `/owner/bookings` | OwnerBookingListScreen (filters: Upcoming / Today / Past / Cancelled; source chip App vs Offline) | `/owner/bookings/:bookingId` |
| `/owner/bookings/new` | ManualBookingScreen (team name, contact phone, date, session, amount collected, payment mode cash/UPI) | save → `/owner/bookings/:id` |
| `/owner/bookings/:bookingId` | OwnerBookingDetailScreen (team, contact masked except for confirmed bookings, add-ons, amounts, mark completed / no-show after start time, "Cancel booking" before start = full refund to team incl. platform fee) | back |
| `/owner/payouts` | OwnerPayoutsScreen (weekly payouts: gross, commission, net, status) | payout row → `/owner/payouts/:payoutId` |
| `/owner/payouts/:payoutId` | PayoutDetailScreen (list of bookings in the period) | back |
| `/owner/ground` | OwnerGroundScreen (ground profile, amenities, sessions & prices, add-ons, cancellation policy; editable) | edit sections inline / bottom sheets; "Switch to Player mode" → `/home` |

Back buttons must work everywhere. Deep links are not required.

## 8. Models (match `03-data-model.md` names, simplified)

`City`, `Area`, `AppUser` (id, name, phone, role: player/owner), `Ground` (id, name, areaId, address, description, pitchType, ballTypesAllowed, sizeCategory, amenities, rating, ratingCount, lat, lng, ownerId, cancellationPolicy), `SessionTemplate` (id, groundId, name: Morning/Afternoon/Full day, startTime, endTime, dayTypes), `PricingRule` (sessionTemplateId, dayType: weekday/weekend, pricePaise), `GroundAddon` (id, groundId, name, kind, pricePaise, maxQty), `Team`, `TeamMember` (userId, name, role: captain/vice/player, primaryRole: bat/bowl/ar/wk, battingStyle, bowlingStyle), `PlayingXi` + `PlayingXiEntry` (userId, battingOrder, isCaptain, isKeeper, isSubstitute), `Preference`, `Booking` (id, groundId, teamId/teamName, sessionTemplateId, date, status, source: app/ownerManual, ballType, addons, sessionPricePaise, addonsPaise, convenienceFeePaise, totalPaise, commissionPaise, ownerAmountPaise, createdAt, cancelledAt, refundPaise), `Review`, `Payout`, `BlockedSession` (groundId, date, sessionTemplateId or whole day, reason).

## 9. Business rules (implement in pure Dart in `lib/domain/`, unit-tested)

1. **Availability**: a session is available on a date if (a) the ground offers it that day, (b) it is not blocked, (c) no `pending_payment`/`confirmed` booking overlaps it. **Full day overlaps Morning and Afternoon** and vice versa. Past dates/sessions are not bookable. Show the next 14 days.
2. **Price**: session price from the pricing rule for weekday/weekend (Sat, Sun and listed public holidays = weekend). Total = session + Σ(add-on price × qty) + convenience fee.
3. **Convenience fee** (paid by team): flat **₹49** per app booking. Constant in one place. Label it "Platform fee".
4. **Owner commission**: **6%** of session + add-ons on app bookings; **0%** on owner manual (offline) bookings. Constant in one place. Owner amount = session + add-ons − commission.
5. **Cancellation refund** (default policy): cancelled more than 48 h before start → 100% of session + add-ons; 24–48 h → 50%; under 24 h → 0%. Platform fee is not refunded. Show the refund amount **before** the player confirms cancelling.
6. **Booking status**: `pendingPayment → confirmed → completed | noShow`, `confirmed → cancelled`, `pendingPayment → expired` (not needed in UI except as a type). Fake payment success moves pending → confirmed.
7. **Fake payment**: payment sheet with UPI (default) / Card options and a **"Simulate failure"** switch (visible, labelled "Prototype"). Pay → 1.5 s spinner → success or failure.
8. **Reviews**: only for `completed` bookings, one per booking.
9. **Privacy**: player phone numbers are never shown to other players. Owners see the booking contact only for confirmed bookings.

All numbers above are dummy and marked [VALIDATE] in research docs. Keep them as named constants in `lib/core/config/business_config.dart` (also: booking window 14 days, payment hold 10 minutes).

## 10. Seed data (Hyderabad, fictional)

All names are **fictional**. Do not use real ground or business names.

- City: Hyderabad. Areas: Gachibowli, Kondapur, Kukatpally, Miyapur, Uppal, LB Nagar, Secunderabad, Shamshabad.
- **8 grounds**, mostly full-size leather-ball, e.g. "Greenfield Cricket Ground" (Gachibowli, turf, floodlights), "Deccan Oval" (Kukatpally, turf), "Lakeview Sports Arena" (Miyapur, matting), "Sunrise Cricket Park" (Uppal), "Riverside XI Ground" (Shamshabad, big outfield, no floodlights), "Heritage Cricket Club Ground" (Secunderabad), "Hilltop Cricket Field" (Kondapur, astro), "Eastside Cricket Arena" (LB Nagar, mini size, tennis + leather).
- Each ground: 2–5 amenities from {floodlights, washroom, parking, pavilion, scoreboard, drinking water, first aid}; rating 3.6–4.8 with 12–140 ratings; 3–6 sample reviews with short comments.
- Sessions per ground: Morning 06:30–12:30, Afternoon 13:00–18:30, Full day 06:30–18:30 (some grounds without Afternoon). Floodlit grounds also have Evening 18:30–22:30.
- Prices (paise, dummy): Morning ₹5,000–₹9,000 weekday, +20–40% weekend; Full day ≈ 1.7× Morning.
- Add-ons per ground (subset): Leather ball (₹650, max 6), Tennis ball (₹120, max 12), Umpire (₹1,500, max 2), Scorer (₹800, max 1), Drinking water 20 L can (₹60, max 10).
- Player demo user: **Ravi Kumar**, captain of **Gachibowli Gladiators** (14 members with realistic Indian names and roles) and member of **Kondapur Strikers** (12 members). Each team has a default Playing XI.
- Ravi's preferences: leather ball, morning, weekend, max ₹10,000, areas Gachibowli + Kondapur.
- Bookings for Ravi: 1 upcoming confirmed (this Saturday, Greenfield, Morning), 3 completed in the past (one already reviewed, two not), 1 cancelled with partial refund.
- Owner demo user: **Srinivas Rao**, owner of Greenfield Cricket Ground. Seed ~25 bookings for Greenfield across the past 4 weeks and next 2 weeks (mix of app and offline, a couple cancelled, one no-show), 2 blocked sessions next week ("Pitch maintenance"), 4 weekly payouts (3 paid, 1 pending).
- Dates must be **relative to today** (generated at startup), so the prototype always looks current.

## 11. Screen details that matter

- **Home**: greeting "Hi Ravi", next booking card (ground, date, session, countdown "in 3 days"), "Book a ground" CTA, "Recommended for you" horizontal list filtered by preferences, "Your teams" chips.
- **Ground list**: search box (name/area), filter chips (Area, Ball type, Price, Floodlights, Pitch type) + "Filters" bottom sheet; pre-apply saved preferences with a visible "Using your preferences · Clear" banner. Card: placeholder image, name, area, pitch type, amenities icons, "from ₹X / session", rating. Map toggle shows a placeholder panel ("Map preview: Google Maps in the real app") with the same list below.
- **Ground detail**: image header, name, area, rating, amenities grid, pitch/size/ball types, sessions with price table (weekday/weekend), add-ons list, cancellation policy, reviews, sticky "Book a session" button.
- **Session picker**: 14-day date strip; for the chosen date list sessions as cards: available (green, price), booked (grey, "Booked"), blocked (grey, "Unavailable"). Ball type selector if the ground allows both.
- **Add-ons**: steppers per add-on, running total. "Skip" allowed.
- **Checkout**: team picker (Ravi's teams), summary (ground, date, session, add-ons), price breakdown (session, add-ons, platform fee, total), cancellation policy summary, payment method, Pay button (red).
- **Confirmation**: big tick, booking id (e.g. `CN-2412-0187`), summary, "Add to calendar" (shows a snackbar "Coming soon"), "Share on WhatsApp" (snackbar "Coming soon").
- **Team detail / XI editor**: members with role chips; XI editor uses `ReorderableListView`; exactly 11 starters required to save, max 4 substitutes; exactly one captain and one keeper among starters; validation messages inline.
- **Owner dashboard**: today's sessions list with status, KPIs (this week's bookings, revenue net of commission, occupancy %), "New booking" alert cards.
- **Owner calendar**: week strip + day view of sessions, colour legend, tap actions as in section 7.
- **Owner ground**: editable price per session per day type (bottom sheet with number field), toggle amenities, add-on prices, block a date range.

- **Help & support**: an item on the player Profile screen and the owner Ground screen; shows a simple screen with a placeholder phone number and email (fictional).

Every list has an empty state, every async load a loading state, and errors show a retry. Use consistent spacing (8-pt grid) and a clean, modern look.

## 12. Tests and quality bar

- `flutter analyze` → **no issues**.
- Unit tests for: availability (including Full day overlap and blocked sessions), price calculation (weekday vs weekend, add-ons, fee), commission (app vs manual), refund tiers (49 h, 30 h, 5 h).
- One widget smoke test: login → grounds → ground detail → session → add-ons → checkout → pay → confirmation.
- `flutter test` → all pass.
- `flutter build apk --debug` succeeds.

## 13. Suggested work order (commit after each)

1. Create project, add packages, theme, router skeleton with placeholder screens for every route. Commit "Scaffold app with routing".
2. Models, repository interfaces, fake repositories, seed data, business rules + unit tests.
3. Auth + player shell: Home, Grounds, Ground detail.
4. Booking flow end-to-end + My bookings + cancel + review + widget test.
5. Teams + Playing XI + Preferences + Profile.
6. Owner mode screens.
7. Polish: empty/loading/error states, consistent styling, analyze + tests clean, debug APK.

### Git and unattended working rules

This build runs **unattended**. Nobody will answer questions while it runs, so:

- Work only on the branch **`prototype/clickable-mvp`**. Check with `git branch --show-current` before the first commit; if you are on another branch, stop and write the reason in `docs/prototype/PROGRESS.md`.
- Commit after each step above with a clear message (`git add` + `git commit`). Never use `--amend`, `reset --hard`, `rebase` or force push.
- **Do not ask questions.** When something is unclear, make the most reasonable choice, note it in `docs/prototype/DEVIATIONS.md`, and continue.
- Keep `docs/prototype/PROGRESS.md` up to date after every step: what is done, what is next, and any problem. If the session stops part-way, the next session continues from this file.
- If a step keeps failing (e.g. a Gradle or SDK problem you cannot fix after a few tries), record it in `PROGRESS.md`, skip that check, and carry on with the rest.
- **When everything in section 14 is done:** run `flutter analyze` and `flutter test` one last time, commit, then push the branch with `git push -u origin prototype/clickable-mvp`. If the GitHub CLI (`gh`) is available and signed in, open a pull request into **`develop`** titled "Clickable MVP prototype", with a summary of what was built, how to run it, and test results. If `gh` isn't available, skip the PR and say so in `PROGRESS.md`.
- **Do not merge** into `develop` or any other branch. A person reviews and merges the pull request.

Do not modify files in `docs/` except `docs/prototype/DEVIATIONS.md` and `docs/prototype/PROGRESS.md`.

## 14. Definition of done

- All routes in section 7 reachable by tapping, with seed data visible.
- A booking made as Ravi appears in Ravi's bookings and in Owner mode (Greenfield) during the same app run; a session blocked in Owner mode is unavailable in the player session picker.
- Quality bar in section 12 met.
- `app/README.md` explains how to run it and lists the demo logins.
- Any deviation from this brief (and why) is written in `docs/prototype/DEVIATIONS.md`.
- `docs/prototype/PROGRESS.md` shows all steps done, and the branch is pushed with a pull request open into `develop` (or the reason it couldn't be).
