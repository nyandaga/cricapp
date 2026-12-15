# CricNation – Data Model (Phase 1 + 1.5, with extension points)

Status: Draft v0.1 · 2026-11-16. Target store: PostgreSQL. IDs are UUIDs; all tables have `created_at`, `updated_at`. Money in integer paise. Times stored in UTC; each ground has a `timezone`.

## 1. Entity overview

```
City ─< Area ─< Ground ─< GroundSlotTemplate
                  │  └─< GroundPricingRule
                  │  └─< GroundAddon
                  │  └─< GroundMedia / GroundAmenity
User ─< TeamMember >─ Team ─< PlayingXI ─< PlayingXIEntry
  │                    │
  │                    └─< Booking >─ Ground
  │                         ├─< BookingAddon
  │                         ├─< Payment ─< Refund
  │                         └─ Review
  └─ Preference (user and team)
Match ─ Innings ─< BallEvent        (Phase 1.5)
```

## 2. Core tables

### Identity and location
- **city**(id, name, state, country, timezone, is_active)
- **area**(id, city_id, name, lat, lng) – e.g. Gachibowli, Kukatpally
- **user**(id, phone UNIQUE, name, email, avatar_url, role[player|owner|admin], status, home_city_id)
- **user_device**(id, user_id, fcm_token, platform)

### Teams
- **team**(id, name, city_id, logo_url, created_by, visibility)
- **team_member**(team_id, user_id, role[captain|vice|player|manager], batting_style, bowling_style, primary_role[bat|bowl|ar|wk], status[invited|active|left]) PK(team_id, user_id)
- **playing_xi**(id, team_id, name, is_default)
- **playing_xi_entry**(xi_id, user_id, batting_order, is_captain, is_keeper, is_substitute)
- **preference**(id, owner_type[user|team], owner_id, ball_type[leather|tennis|any], time_of_day[morning|afternoon|evening|night|any], day_type[weekday|weekend|any], max_budget_paise, preferred_area_ids[], extra jsonb)

### Grounds and inventory
- **ground_owner**(id, user_id, business_name, gstin, payout_account_ref, kyc_status)
- **ground**(id, owner_id, city_id, area_id, name, description, address, lat, lng, pitch_type[turf|matting|cement|astro], ball_types_allowed[], size_category[full|mini|box], capacity, status[draft|active|paused], cancellation_policy_id, avg_rating, rating_count)
- **ground_amenity**(ground_id, amenity_code) – floodlights, washroom, parking, pavilion, scoreboard, drinking_water, first_aid
- **ground_media**(id, ground_id, url, kind, sort_order)
- **ground_slot_template**(id, ground_id, day_of_week, start_time, end_time, duration_minutes, is_active) – weekly pattern
- **ground_slot_exception**(id, ground_id, date, start_time, end_time, kind[blocked|extra_open], reason) – holidays, tournaments, maintenance
- **ground_pricing_rule**(id, ground_id, session_template_id, day_type, price_paise, valid_from, valid_to, priority) – **price is per session**, not per hour. A `ground_slot_template` row represents a session (e.g. Morning 06:00–12:00, Afternoon 13:00–19:00, Full day); `duration_minutes` is informational.
- **ground_addon**(id, ground_id, name, kind[ball|umpire|scorer|equipment|water|other], price_paise, stock_per_slot)
- **cancellation_policy**(id, name, rules jsonb) – e.g. `[{"hours_before":48,"refund_pct":100},{"hours_before":24,"refund_pct":50},{"hours_before":0,"refund_pct":0}]`

### Booking and payments
- **booking**(id, ground_id, team_id, booked_by, slot_range tstzrange, status[pending_payment|confirmed|cancelled|completed|no_show|expired], source[app|owner_manual], ball_type, total_paise, platform_fee_paise, owner_amount_paise, expires_at, cancel_reason)
  - **Constraint (prevents double booking)**: `EXCLUDE USING gist (ground_id WITH =, slot_range WITH &&) WHERE (status IN ('pending_payment','confirmed'))`
  - A job expires `pending_payment` rows after ~10 minutes.
- **booking_addon**(booking_id, addon_id, qty, unit_price_paise)
- **payment**(id, booking_id, gateway, gateway_order_id, gateway_payment_id, amount_paise, status[created|paid|failed|refunded], method, raw jsonb)
- **refund**(id, payment_id, amount_paise, reason, status, gateway_refund_id)
- **payout**(id, owner_id, period_start, period_end, gross_paise, commission_paise, net_paise, status, reference)
- **review**(id, booking_id UNIQUE, ground_id, reviewer_id, rating 1–5, comment, owner_reply)
- **notification**(id, user_id, type, payload jsonb, sent_at, read_at)

### Matches and scoring (Phase 1.5; designed for offline sync later)
- **match**(id, booking_id NULL, team_a_id, team_b_id, overs_per_side, ball_type, toss_winner_id, toss_decision, status, result jsonb, scored_by)
- **innings**(id, match_id, batting_team_id, bowling_team_id, number, target NULL)
- **ball_event**(id, innings_id, seq, over_no, ball_in_over, batter_id, non_striker_id, bowler_id, runs_bat, extras_type, extras_runs, wicket_type, dismissed_id, fielder_id, client_id, client_ts, device_id)
  - Append-only event log; `client_id` is idempotent so offline devices can sync later.
- **match_player**(match_id, team_id, user_id NULL, display_name) – allows guests without accounts.
- Stats are **derived** (materialized views or nightly jobs): `player_stats`, `team_stats`, `ground_stats`.

## 3. Key rules
- **City-scoped**: grounds, teams and searches are filtered by `city_id` → multi-city expansion needs no schema change.
- **Slot generation**: availability = templates + exceptions − existing bookings, computed on demand or cached per ground/day.
- **Soft deletes** for user-facing entities; payments and bookings are never hard-deleted.
- **Privacy**: phone numbers are never shown publicly; stats are public only for opted-in profiles/teams.
- **Auditing**: an `audit_log`(actor, action, entity, before/after) table for owner/admin changes to prices and bookings.

## 4. Future extension tables (not built yet)
`follow`, `post`/`video_clip`, `tournament`, `tournament_team`, `fixture`, `workshop`, `workshop_enrollment`, `subscription`, `product`/`order`/`emi_application`, `ground_lease_contract`, `livestream_session`, `incident_report`.

## 5. Indexing notes
- `booking(ground_id, slot_range)` GiST (via the exclusion constraint); `booking(team_id, status)`.
- `ground(city_id, area_id, status)`; PostGIS `geography(lat,lng)` index for "near me".
- `ball_event(innings_id, seq)` unique.
