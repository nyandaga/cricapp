# Deviations from the prototype brief

1. **`material_ui` package.** The installed Flutter (3.50.1) deprecates `package:flutter/material.dart` in favour of `package:material_ui/material_ui.dart`, and `flutter create` adds `material_ui` to `pubspec.yaml`. The app imports `material_ui` so `flutter analyze` stays clean. It is not an extra third-party choice; it is the Material library itself.
2. **Extra folder `lib/features/shell/`** holds the two bottom-navigation shells (player and owner). The brief's folder list had no place for them.
3. **Extra routes** `/profile/help` and `/owner/ground/help` for "Help & support" (the brief lists the item but no route).
4. **Payouts include app bookings only** (completed or no-show). Offline bookings are paid to the owner directly, so they have no platform payout.
5. **Providers refetch via a revision counter** (`dataRevisionProvider`) after every mutation instead of per-provider invalidation. Simple and keeps player and owner views in sync.
6. **Owner phone visibility:** the booking contact number is shown unmasked only while a booking is `confirmed` (brief section 9.9); completed, cancelled and no-show bookings show it masked.
