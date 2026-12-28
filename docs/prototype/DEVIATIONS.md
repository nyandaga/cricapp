# Deviations from the prototype brief

1. **`material_ui` package.** The installed Flutter (3.50.1) deprecates `package:flutter/material.dart` in favour of `package:material_ui/material_ui.dart`, and `flutter create` adds `material_ui` to `pubspec.yaml`. The app imports `material_ui` so `flutter analyze` stays clean. It is not an extra third-party choice; it is the Material library itself.
2. **Extra folder `lib/features/shell/`** holds the two bottom-navigation shells (player and owner). The brief's folder list had no place for them.
3. **Extra routes** `/profile/help` and `/owner/ground/help` for "Help & support" (the brief lists the item but no route).
4. **Payouts include app bookings only** (completed or no-show). Offline bookings are paid to the owner directly, so they have no platform payout.
5. **Providers refetch via a revision counter** (`dataRevisionProvider`) after every mutation instead of per-provider invalidation. Simple and keeps player and owner views in sync.
6. **Owner phone visibility:** the booking contact number is shown unmasked only while a booking is `confirmed` (brief section 9.9); completed, cancelled and no-show bookings show it masked.
7. **Team management permissions:** only the captain or vice-captain sees "Edit" (Playing XI) and "Invite player" on a team (later also matches, fees and team grounds; see `team-features-spec.md`). Ravi is captain of Gachibowli Gladiators (can edit) and a plain member of Kondapur Strikers (view only). The brief did not specify who may edit.
8. **Demo tools section** on Profile is always visible (not tied to `kDebugMode`), so testers using a release APK can still switch to Owner mode. When the demo player switches to Owner mode they see the Greenfield owner dashboard (the owner ground falls back to the first ground).
9. **Phone numbers** are stored on team members (changed 2026-12-28, was not stored) so the captain and vice-captain can open a WhatsApp chat. The app never displays them.
10. **Cancellation policy text is editable by the owner, but refunds always use the default tiers** (48 h / 24 h, constants in `business_config.dart`). Per-ground refund rules are a later phase.
11. **Owner calendar** shows one week at a time (Mon–Sun) with previous/next week buttons, rather than the 14-day booking window.
12. **Owner "Block dates"** (date range) blocks whole days and skips days that already have a pending or confirmed booking; the snackbar says how many were skipped.
13. **Occupancy %** is counted over the atomic sessions (Morning, Afternoon, Evening): a Full day booking fills Morning and Afternoon, and blocked sessions are left out of capacity. Logic and tests are in `lib/domain/owner_stats.dart`.
14. **Links leave the app:** WhatsApp, UPI and maps open through `url_launcher`. The app itself still makes no network calls. If nothing can open a link, the text is copied instead.
15. **Invite player** records the player directly; no SMS is sent, although the sheet says they get an invite.
16. **Colour theme** (changed 2026-12-28): pitch green on cream, matching the Dugout web app, instead of the navy and red in brief section 5. Colours are in `lib/core/theme/app_theme.dart`.
17. **Home is the player page** (changed 2026-12-28): header with Overview, Stats and Records tabs, replacing the greeting screen in the brief. See `player-page-spec.md`.
18. **Ball-by-ball scoring** (added 2026-12-28) brings part of roadmap Phase 1.5 into the prototype. See `scoring-spec.md`.
19. **Data is saved on the phone** (added 2026-12-28), where the brief keeps it in
    memory only.
