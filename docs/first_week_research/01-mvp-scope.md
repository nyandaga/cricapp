# CricNation – MVP Scope (Hyderabad launch)

Status: Draft v0.1 · 2026-11-16

## 1. Vision
A platform where cricketers organise their teams and book cricket grounds (and related gear/amenities) in their city. Launch in **Hyderabad**, design for multi-city from day one.

## 2. Users
| Role | Needs |
|---|---|
| Player / Captain | Create team, set XI and preferences, find and book grounds, pay |
| Ground owner / manager | List ground, set slots and pricing, accept bookings, get payouts |
| Admin (CricNation ops) | Onboard grounds, handle disputes/refunds, view demand data |

## 3. Guiding principles
- Booking is the marketplace; everything else is secondary until booking works.
- Supply first: no ground inventory = no product.
- Offline-tolerant (grounds often have poor connectivity).
- Multi-city ready (city is a first-class entity), Hyderabad-only content at launch.

## 4. MVP (Phase 1) – IN scope
1. **Auth**: phone OTP login (India-first), basic profile.
2. **Teams**: create team, invite players, save a playing XI (batting order, roles, captain/keeper).
3. **Preferences**: ball type (leather/tennis), time of day, weekday/weekend, budget, preferred area.
4. **Ground discovery**: list + map, filters (area, ball type, price, amenities, pitch type, floodlights), photos, reviews (read-only at first).
5. **Booking and payment**: slot selection, price, UPI/card payment (Razorpay), confirmation, cancellation and refund policy, reminders (push/SMS/WhatsApp).
6. **Ground owner mobile app** (a role within the same Flutter app or a lightweight sibling app): ground profile, session calendar, per-session pricing, block dates, booking list with push/WhatsApp alerts, manual (offline) booking entry, payout report.
7. **Admin portal**: ground onboarding, booking oversight, refunds, basic demand dashboard.
8. **Add-ons at booking** (simple): balls, umpire, scorer, drinking water, etc. as priced add-ons per ground (no separate store/marketplace).
9. **Post-match**: rate ground, rate opponent (optional).
10. **Team management** (added 2026-12-28): join codes, matches and availability, per-match XI, match fee tracking over UPI, team grounds. See `../prototype/team-features-spec.md`.
11. **Player page** (added 2026-12-28): details, stats and records from figures typed in after a match. See `../prototype/player-page-spec.md`.
12. **Ball-by-ball scoring** (added 2026-12-28, brought forward from Phase 1.5): online or offline sync is still to come. See `../prototype/scoring-spec.md`.

## 5. Phase 1.5 (fast follow, still pre-"social")
- Manual/online **scorer** (online first; offline sync later), basic team and player stats.
- Over-rate timer and a *link* to official Laws of Cricket.

## 6. OUT of scope for MVP (see roadmap)
Offline BLE scoring, DLS, live multi-phone streaming, social feed/profiles, video highlights, tournaments, workshops, health/emergency checks, EMI/equipment store, ground analytics (premium), ground leasing and contracts, coaching.

## 7. Key product decisions / risks
| Topic | Decision / risk |
|---|---|
| Ground supply | Target 15–25 grounds in Hyderabad before public launch; manual onboarding by ops |
| Double booking | Enforced at DB level (see data model); owners can also take offline bookings via portal |
| Payments | Platform collects, takes commission, pays out to owner (needs Razorpay Route or similar; check RBI/GST implications) |
| ICC / MCC rules | Laws of Cricket are MCC copyright; link out or obtain licence, do not reproduce text |
| Medical features | Liability risk; only emergency contacts/first-aid guidance, no diagnosis |
| DLS | Official DLS Standard Edition tables are licensed; verify before implementing |
| Cancellations/no-shows | Define policy (e.g. full refund >48h, 50% 24–48h, none <24h) per ground |

## 8. Success metrics (first 3 months post-launch)
- Active grounds listed, bookings/week, booking conversion (search → paid), repeat-booking rate, slot utilisation per ground, cancellation rate, avg. rating.

## 9. Decisions (2026-11-16)
1. **Commission**: percentage per booking is the plan. See `06-commission-model-review.md` for risks and mitigations (disintermediation is the main one).
2. **Owners use a mobile app** (not a web portal), since all owners use phones. Admin stays a web portal.
3. **Pricing is per session** (not per hour), e.g. morning / afternoon / full day.
4. **Primary target: full-size leather-ball grounds.** Box/turf cricket is deferred; its pricing and slot patterns need research before it is added.

## 10. Open questions
1. Session definitions and typical prices for Hyderabad leather grounds (needs field research in Phase 0).
2. Box/turf cricket pricing and whether to include it at all in year 1.
3. Commission rate and payout timing (see commission review).
