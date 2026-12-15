# CricNation – Roadmap

Status: Draft v0.1 · 2026-11-16. Durations assume a small team (2–4 devs) and are rough estimates.

| Phase | Theme | Rough timing |
|---|---|---|
| 0 | Validation and foundations | Month 0–1 |
| 1 | MVP: teams + ground booking (Hyderabad) | Month 1–4 |
| 1.5 | Scoring (online) and stats | Month 4–6 |
| 2 | Offline scoring, DLS, over-rate, rules | Month 6–9 |
| 3 | Community: profiles, feed, local tournaments | Month 9–13 |
| 4 | Monetisation and premium | Month 12–16 |
| 5 | Live streaming and supply expansion | Month 14–20 |
| 6 | Scale: multi-city, partnerships, coaching | Month 18+ |

## Phase 0 – Validation and foundations
- Talk to 20+ captains and 10+ ground owners in Hyderabad; confirm pricing, slot patterns, pain points.
- Sign LOIs with 10–15 grounds; collect real availability and rate cards.
- Finalise commission model, cancellation policy, legal entity, GST and payment gateway onboarding.
- Clickable UI prototype (Figma); finalise data model and tech stack.
- **Exit**: grounds committed, prototype tested with 10 captains.

## Phase 1 – MVP
- Auth, teams and playing XI, preferences.
- Ground listing, search, map, filters.
- Booking, payments, refunds, notifications.
- Owner web portal, admin portal.
- Add-ons at booking.
- **Exit**: ≥15 grounds live, ≥100 paid bookings, owners confirm payouts work.

## Phase 1.5 – Online scoring and stats
- Ball-by-ball scorer (online), scorecards, team and player stats (public).
- Link to official Laws of Cricket; over-rate timer.
- **Exit**: >40% of bookings produce a scored match.

## Phase 2 – Offline scoring and match tools
- Offline-first scoring with sync; BLE / local multi-device sync for two scorers/teams (feasibility spike first).
- DLS calculator (after licence/legal check), over-rate penalties.
- Dispute helper (links/summaries of laws, not reproduced text).

## Phase 3 – Community
- Player profiles, follow graph, highlights feed (short video, moderation needed), local tournament discovery and fixtures.
- Ground reviews with verified-booking badges.

## Phase 4 – Monetisation
- Premium tier: ground analytics (avg. score, bat/bowl first), workshops.
- Tournament hosting with grounds (entry fees, fixtures, brackets).
- Equipment marketplace with partners; EMI via financing partner.

## Phase 5 – Live streaming and supply
- Multi-phone live telecast (use a managed streaming provider), match overlays from scoring data.
- Demand heatmaps → identify overbooked zones; lease/partner with underused grounds, contracts with teams.

## Phase 6 – Scale
- Second city (Bengaluru/Chennai/Pune candidates), city-config tooling.
- Coaching and training centralised with bookings.
- Health and emergency features with medical advisors and legal review.

## Dependencies and risks
- Ground supply and quality is the main business risk; ops cost grows with cities.
- Payments and payout compliance can delay Phase 1; start onboarding in Phase 0.
- Video features add moderation, storage and bandwidth cost; defer until user base exists.
- BLE scoring and streaming are technical-risk items; run spikes early (Phase 1) so Phase 2 is estimated well.
