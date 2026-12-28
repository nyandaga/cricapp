# CricNation – Functional Guide

Status: v0.2 · 2026-12-28 · Audience: product, developers, testers, partners
Related: [Technical Guide](technical-guide.md) · [Architecture (HTML)](architecture.html) · [Player Guide](user-guide-players.md) · [Ground Owner Guide](user-guide-ground-owners.md) · [MVP scope](../first_week_research/01-mvp-scope.md)

This guide describes **what the app does and the rules it follows**. It covers the Phase 1 MVP and states, for each feature, how much of it the clickable prototype implements.

> Numbers such as the platform fee (₹49), commission (6%) and refund tiers are **placeholders to be validated** in Phase 0 research (see `06-commission-model-review.md`). They live in one config file so they can change easily.

---

## 1. Product summary

CricNation lets amateur cricket teams in Hyderabad **find, book and pay for full-size cricket grounds**, and lets ground owners **fill their sessions and get paid** without phone calls and WhatsApp chasing. Team management (squad, matches, availability, playing XI, match fees, team grounds) supports the booking flow. Scoring, stats, community and streaming come in later phases.

**Launch focus:** Hyderabad, full-size leather-ball grounds, pricing per session (not per hour). The design is multi-city from day one.

## 2. Glossary

| Term | Meaning |
|---|---|
| **Player** | Any user who plays; can belong to several teams |
| **Captain** | A team member with rights to manage the team and book on its behalf |
| **Ground owner** | Person or business that lists a ground; uses Owner mode |
| **Admin / Ops** | CricNation staff using the internal admin portal |
| **Session** | A fixed block of ground time sold as one unit: Morning (06:30–12:30), Afternoon (13:00–18:30), Full day (06:30–18:30), Evening (18:30–22:30, floodlit grounds only). Times vary per ground. |
| **Weekday / weekend price** | Each session has two prices; Saturday, Sunday and public holidays use the weekend price |
| **Add-on** | Extra item or service bought with a booking: balls, umpire, scorer, drinking water |
| **Platform fee** | Flat convenience fee paid by the team on app bookings (placeholder ₹49) |
| **Commission** | Percentage CricNation keeps from the owner's share on app bookings (placeholder 6%); 0% on the owner's own offline bookings |
| **Offline (manual) booking** | A booking the owner enters for a customer who booked by phone or in person |
| **Blocked session** | A session the owner has made unavailable (maintenance, private event) |
| **Match** | A fixture on a team's list: opponent, date and time, venue, format, fee per player, home or away |
| **Manager** | A team's captain or vice-captain |
| **Match fee** | Money a player owes the team for a match, paid straight to the treasurer's UPI ID. Separate from ground booking payments. |
| **Join code** | 6-character code that lets a player join a team |
| **Playing XI** | The 11 starters of a team for a match, with batting order, captain and wicket-keeper, plus up to 4 substitutes |
| **Payout** | Weekly transfer of the owner's earnings from app bookings |

## 3. Users and roles

| Role | Can do | Where |
|---|---|---|
| Player | Log in, set preferences, join teams, view bookings of their teams, rate grounds | Mobile app |
| Captain | Everything a player can, plus create/edit teams, invite and remove players, add matches, set the XI, raise fees, manage team grounds, book and cancel grounds. A vice-captain can do the team management actions too. | Mobile app |
| Ground owner | Manage ground profile, sessions, prices, add-ons, blocked dates; see and manage bookings; add offline bookings; see payouts; reply to reviews | Mobile app, Owner mode |
| Admin | Onboard grounds and owners, oversee bookings, handle disputes and refunds, view demand data | Admin web portal (not in prototype) |

One person can be both a player and an owner and switch modes from the Profile screen.

## 4. Feature catalogue

Legend for **Prototype**: ✅ implemented with dummy data · ◐ partly (UI only or simplified) · ✖ not in prototype.

### 4.1 Authentication and profile
| ID | Feature | Rules | Prototype |
|---|---|---|---|
| AUTH-1 | Phone OTP login | Indian mobile number (+91, 10 digits). OTP valid 5 minutes, 3 attempts, resend after 30 s. New numbers create an account. | ◐ any number, OTP `123456` |
| AUTH-2 | Basic profile | Name, photo, home city, primary role (bat/bowl/all-rounder/keeper), batting and bowling style | ◐ view only |
| AUTH-3 | Mode switch | Users with an owner account can switch between Player and Owner mode | ✅ |
| AUTH-4 | Logout | Clears the session on this device | ✅ |

### 4.2 Preferences
| ID | Feature | Rules | Prototype |
|---|---|---|---|
| PREF-1 | Personal preferences | Ball type (leather/tennis/any), time of day, weekday/weekend, max budget per session, preferred areas | ✅ |
| PREF-2 | Preferences pre-fill search | Ground search starts filtered by preferences, with a visible "Using your preferences · Clear" banner | ✅ |
| PREF-3 | Team preferences | Same fields stored per team (captain edits) | ✖ |

### 4.3 Teams and Playing XI
| ID | Feature | Rules | Prototype |
|---|---|---|---|
| TEAM-1 | Create and edit team | Name (unique per city), short name, home area, logo, treasurer UPI ID and payee name. Creator becomes captain. | ◐ no logo upload |
| TEAM-2 | Invite players | Invite by phone number or share link; invitee accepts to join. Status: invited → active → left. | ◐ adds as "Invited"; no SMS is sent |
| TEAM-3 | Member roles | Captain, vice-captain, player, manager; playing role bat/bowl/AR/WK | ✅ |
| TEAM-4 | Playing XI | Exactly 11 starters, up to 4 substitutes, exactly one captain and one wicket-keeper among starters, batting order 1–11. A team can save several XIs and mark one as default. | ✅ (one XI per team) |
| TEAM-5 | Multiple teams | A player can be in several teams; booking asks which team it is for | ✅ |
| TEAM-6 | Join with a code | Enter the team's 6-character code. The code can be shared on WhatsApp. | ✅ |
| TEAM-7 | Squad | Jersey number, filter by role, WhatsApp a player, remove a player. The captain and yourself cannot be removed. | ✅ |

### 4.3.1 Matches, team sheet, fees and grounds
"Manager" means captain or vice-captain.

| ID | Feature | Rules | Prototype |
|---|---|---|---|
| MAT-1 | Add a match | Manager only. Can be prefilled from a confirmed ground booking; warns if that booking is cancelled. Status: Confirmed, Awaiting opponent, Declined. | ✅ |
| MAT-2 | Availability | Available, Maybe, Out or No reply. Players set their own; managers set anyone's. | ◐ players cannot reply from their own phones |
| MAT-3 | Poll and nudges | Pre-filled WhatsApp messages to the group, or to players who have not replied | ✅ |
| XI-1 | XI per match | Starts from the default XI without players marked Out; same rules as TEAM-4 | ✅ |
| XI-2 | Share team sheet | Preview, then send to the group on WhatsApp | ✅ |
| FEE-1 | Raise a fee | For the whole squad or players available for a match; nobody is charged twice for one match | ✅ |
| FEE-2 | Ledger | Due, Paid and All filters with totals; mark paid and undo (by hand) | ✅ |
| FEE-3 | Remind and pay | WhatsApp reminder with amount and UPI ID; players get a "Pay" button for their own fee that opens a UPI app | ◐ payment is not confirmed automatically |
| GRD-T1 | Team grounds | Name, address, map link, notes; usable as a match venue | ✅ no map pin picker |
| GRD-T2 | Directions and sharing | Opens the maps app; location can be shared on WhatsApp | ✅ |

### 4.3.2 Player page
The landing page after login.

| ID | Feature | Rules | Prototype |
|---|---|---|---|
| PLY-1 | Player details | Name, age (5–90), playing role, batting and bowling style, photo, primary team. Name and styles also update squads. | ✅ |
| PLY-2 | Overview | Header in the primary team's colours, upcoming matches from all teams, next booking | ✅ |
| PLY-3 | Match figures | Entered after a match starts. Managers set the result and anyone's figures; players set their own. | ◐ self-reported |
| PLY-4 | Stats | Batting, bowling and fielding totals and averages; filters by format, year, team, opponent, ground | ✅ starts empty |
| PLY-5 | Records | Best score and figures, milestones, leaders of the primary team | ✅ starts empty |
| TEAM-8 | Logo and colours | Captain or vice-captain uploads a logo (colour picked from it) or chooses team and accent colours | ✅ |

### 4.3.3 Ball-by-ball scoring
| ID | Feature | Rules | Prototype |
|---|---|---|---|
| SCR-1 | Set up | Manager only. Overs, players (2–11 a side), opponent names, toss. | ✅ |
| SCR-2 | Score a ball | Runs, wide, no ball, bye, leg bye, penalty and the wicket types. A wide or no ball adds one run and is bowled again. | ✅ |
| SCR-3 | Laws applied | Strike changes on odd runs and at the end of an over; no bowler bowls two overs running; a no ball gives a free hit; only bowled, caught, LBW, stumped and hit wicket count for the bowler. | ✅ |
| SCR-4 | Corrections | Undo ball by ball, swap strike, change bowler, retire hurt or out, change overs, end innings | ✅ |
| SCR-7 | Edit a ball | Tap a ball of the current over to change or remove it. Refused if later balls would no longer make sense. | ✅ |
| SCR-8 | Where it went | Optional tap on one of eight areas, mirrored for left-handers; added to the commentary line | ✅ |
| SCR-9 | Saved on the phone | Scores and all other changes survive a restart | ✅ |
| SCR-10 | Correct a finished match | Manager taps Correct score, then undoes or edits balls; result and figures update. A change that leaves balls after the winning run is refused. | ✅ |
| SCR-5 | Match centre | Summary, Scorecard and Commentary while the match is on and after; share on WhatsApp | ◐ on the scorer's phone only |
| SCR-6 | Result | Won, lost or tied with the margin; our players' figures feed Stats and Records | ✅ |

Not included: DLS, super overs, powerplays, bowler over limits, wagon wheel, charts.

### 4.4 Ground discovery
| ID | Feature | Rules | Prototype |
|---|---|---|---|
| GRD-1 | Ground list | Active grounds in the user's city, sorted by relevance (preferences), then rating | ✅ |
| GRD-2 | Search and filters | Search by name/area. Filters: area, ball type, price range, floodlights, pitch type (turf/matting/cement/astro), size (full/mini) | ✅ |
| GRD-3 | Map view | Grounds as map pins, "near me" | ◐ placeholder panel |
| GRD-4 | Ground details | Photos, address, description, amenities, pitch type, size, ball types, sessions with weekday/weekend prices, add-ons, cancellation policy, rating and reviews | ✅ |
| GRD-5 | Reviews (read) | Average rating and recent reviews with owner replies | ✅ |

### 4.5 Booking and payment
| ID | Feature | Rules | Prototype |
|---|---|---|---|
| BKG-1 | Choose date and session | Next 14 days. A session shows Available (with price), Booked, or Unavailable (blocked). Past sessions are hidden. | ✅ |
| BKG-2 | Ball type | Chosen at booking if the ground allows both leather and tennis | ✅ |
| BKG-3 | Add-ons | Quantity per add-on within the ground's maximum; optional | ✅ |
| BKG-4 | Checkout | Choose team; see summary, price breakdown, cancellation policy; choose UPI or card | ✅ |
| BKG-5 | Payment | Booking is held for 10 minutes as "pending payment". Paid → confirmed. Not paid in time → expired and the session is released. | ◐ simulated, with "Simulate failure" switch |
| BKG-6 | Confirmation | Booking ID, summary, add to calendar, share on WhatsApp | ◐ share/calendar show "Coming soon" |
| BKG-7 | My bookings | Upcoming, Past, Cancelled tabs; details per booking | ✅ |
| BKG-8 | Cancel booking | Captain (or the person who booked) can cancel before start. Refund preview shown before confirming. | ✅ |
| BKG-9 | Reminders | Push + WhatsApp/SMS 24 h and 2 h before start | ✖ |
| BKG-10 | Rate ground | After a completed booking: 1–5 stars + comment; one review per booking | ✅ |

### 4.6 Owner mode
| ID | Feature | Rules | Prototype |
|---|---|---|---|
| OWN-1 | Dashboard | Today's sessions, this week's bookings, net revenue, occupancy %, new booking alerts | ✅ |
| OWN-2 | Calendar | Week view of sessions coloured Free / Booked / Blocked; tap to act | ✅ |
| OWN-3 | Booking list and detail | Filters Upcoming / Today / Past / Cancelled; source App or Offline; mark Completed or No-show after start time | ✅ |
| OWN-4 | Offline booking | Enter team name, contact, date, session, amount collected and payment mode (cash/UPI). Blocks the session for app users. 0% commission. | ✅ |
| OWN-5 | Block sessions | Block one session, a day, or a date range with a reason; only when no confirmed booking exists | ✅ |
| OWN-6 | Ground profile | Edit description, amenities, sessions and times, weekday/weekend prices, add-ons and prices, cancellation policy (from allowed templates) | ◐ prices, amenities, add-ons, blocks editable |
| OWN-7 | Payouts | Weekly payout list: gross, commission, net, status (pending/paid), bookings included | ✅ |
| OWN-8 | New booking alerts | Push + WhatsApp when a team books | ✖ (shown as dashboard cards) |
| OWN-9 | Reply to reviews | One public reply per review | ✖ |

### 4.7 Admin portal (not in prototype)
Ground onboarding (KYC, payout account, photos), booking oversight and search, manual refunds and dispute notes, owner payout reconciliation, demand dashboard (searches vs availability by area and session).

## 5. Business rules

### 5.1 Availability
A session on a date is **available** when all are true:
1. The ground offers that session on that day.
2. The date is within the next 14 days and the session has not started.
3. It is not blocked by the owner.
4. No `pending payment` or `confirmed` booking overlaps it. **Full day overlaps Morning and Afternoon**, so booking one makes the others unavailable.

In the real system the database enforces rule 4 (an exclusion constraint), so two teams can never pay for the same slot, even if they tap Pay at the same moment.

### 5.2 Pricing
```
Total paid by team = session price (weekday or weekend)
                   + Σ (add-on price × quantity)
                   + platform fee (₹49, app bookings only)
```
**Example:** Greenfield, Saturday Morning ₹9,000 + 4 leather balls (4 × ₹650 = ₹2,600) + 1 umpire ₹1,500 + platform fee ₹49 = **₹13,149**.

### 5.3 Owner earnings
```
Owner amount = (session price + add-ons) − commission
Commission   = 6% of (session + add-ons) for app bookings; 0% for offline bookings
```
**Example (same booking):** session + add-ons = ₹13,100; commission 6% = ₹786; owner receives **₹12,314**. The ₹49 platform fee goes to CricNation.

### 5.4 Cancellation and refunds (default policy)
| Cancelled before session start | Refund of session + add-ons |
|---|---|
| More than 48 hours | 100% |
| 24 to 48 hours | 50% |
| Less than 24 hours | 0% |

- The platform fee is not refunded.
- If the **owner** cancels (e.g. rain-damaged pitch), the team gets 100% including the platform fee, and the owner is notified about the reliability impact.
- Rain or bad weather after the session starts: no automatic refund; handled by the owner/ops case by case (rule to be validated).
- Refunds go back to the original payment method (typically 5–7 working days for cards, faster for UPI).

### 5.5 Booking lifecycle
```
            pay within 10 min                session ends
pending_payment ───────────────► confirmed ───────────────► completed
     │                              │   └──── owner marks ───► no_show
     │ timeout                      │ cancel (team or owner)
     ▼                              ▼
  expired                       cancelled (refund per policy)
```
Offline bookings start directly as `confirmed` with source "Offline".

### 5.6 Privacy
- The app never shows another player's phone number. Managers can message players on WhatsApp, which reveals the number to the person sending.
- Owners see the booking contact (captain name and phone) only for confirmed bookings at their ground.
- Team and player stats (later phases) are public only for opted-in profiles and teams.

## 6. Notifications (Target)

| Event | Player / captain | Owner |
|---|---|---|
| Booking confirmed | Push + WhatsApp with booking ID | Push + WhatsApp "New booking" |
| Reminder | 24 h and 2 h before | Morning summary of today's sessions |
| Cancelled | Confirmation + refund amount | Push + WhatsApp |
| Refund processed | Push | n/a |
| Payout sent | n/a | Push with amount and period |
| Review received | n/a | Push |

## 7. Main user journeys

1. **Captain books a ground:** Home → Grounds (pre-filtered) → Ground detail → Session → Add-ons → Checkout (choose team, pay) → Confirmation → appears in My bookings and the owner's calendar.
2. **Captain cancels:** My bookings → booking → Cancel → refund preview → confirm → moves to Cancelled tab.
3. **Captain prepares for a match:** Teams → team → Matches → add match → post the availability poll → enter replies → set the match XI → send the team sheet → raise fees.
4. **Owner takes a phone booking:** Owner Dashboard → Add offline booking → details → Save → session shows Booked for everyone.
5. **Owner blocks maintenance:** Calendar → free session → Block → reason → session shows Unavailable to players.
6. **Owner checks money:** Payouts → week → bookings, commission and net amount.

## 8. Out of scope for MVP

Players replying from their own phones, real invitations, payment confirmation and opponent requests between teams need a backend and are not in the prototype.

Offline/BLE scoring, DLS, live streaming, social feed and profiles, video highlights, tournaments, workshops, health and emergency checks, equipment store and EMI, ground analytics (premium), ground leasing, coaching. See `02-roadmap.md` for when each is planned.

## 9. Open questions (to settle in Phase 0)

1. Real session definitions and prices for Hyderabad leather grounds.
2. Commission rate, platform fee and payout timing; whether owner-sourced bookings stay at 0%.
3. Advance (partial) payment vs full payment at booking.
4. Weather / rain-out refund rule.
5. Whether box/turf cricket is added in year 1.
6. Languages needed (Telugu, Hindi, English).
