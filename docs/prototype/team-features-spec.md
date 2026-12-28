# Team management features

Added 2026-12-28. Extends `prototype-brief.md`. Source: a comparison with a team
manager web app ("Dugout"), which found 21 features CricNation lacked or only
partly had. Branch: `prototype/nandu-lovable-features`.

The prototype rules still apply: Flutter, Riverpod, repository interfaces with
in-memory fakes, money as integer paise, business rules in `lib/domain/` with
unit tests. No backend and no network calls from the app.

## Who can do what

"Manager" means the team's captain or vice-captain.

| Action | Manager | Player |
|---|---|---|
| Edit team details, invite, remove players | yes | no |
| Message a player on WhatsApp | yes | no |
| Add, edit status of, or delete a match | yes | no |
| Set availability | anyone's | own only |
| Set the XI, share the team sheet, send poll and nudges | yes | no |
| Raise fees, mark paid or unpaid, send reminders | yes | no |
| Pay a fee in a UPI app | own only | own only |
| Add or remove team grounds | yes | no |
| Get directions | yes | yes |

## Decisions

- **Phone numbers** are now stored on team members so managers can message them.
  The app never displays another player's number. WhatsApp itself shows the
  number to the person who sends the message.
- **Payments** go directly from player to the treasurer's UPI ID. The app cannot
  confirm them, so a manager marks a fee paid by hand. No platform fee or
  commission applies.
- **No hosted payment page.** A WhatsApp reminder carries the amount and UPI ID as
  text. Members using the app get a "Pay" button that opens a UPI app.
- **No map pin picker.** A team ground has an address and an optional pasted map
  link. "Directions" opens the link, or a map search for the address.
- **WhatsApp, UPI and maps** open in other apps (`url_launcher`). If nothing can
  open the link, the text is copied to the clipboard instead.
- **Demo data** uses UPI IDs ending `@demo`, which no bank accepts, so a test
  payment cannot reach a real account.

## Phases

### Phase 1: team and squad
- Team has short name, treasurer UPI ID, payee name and a 6-character join code.
- Create and edit team screens; "Join with code" screen.
- Share the join code on WhatsApp.
- Members have a jersey number and phone.
- Squad tab: filter by role, WhatsApp a player, remove a player. The captain and
  yourself cannot be removed. Removing a player also removes them from lineups.
- Team page has tabs: Overview, Squad, Matches, Fees.

### Phase 2: matches and availability
- Match: opponent, date and time, venue, format, fee per player, home or away,
  status (Confirmed, Awaiting opponent, Declined).
- A confirmed ground booking can prefill a match. A match whose booking was
  cancelled shows a warning.
- Availability per player per match: Available, Maybe, Out, No reply.
- "Post poll to group" and "Nudge" (for players with no reply).
- Overview tab shows the next match and reply counts.

### Phase 3: team sheet
- An XI per match, starting from the default XI without players marked Out.
- Same rules as the default XI: 11 starters, up to 4 substitutes, one captain,
  one wicket-keeper.
- Team sheet preview and "Send to group".

### Phase 4: match fees
- Raise a fee for the whole squad or for players available for a match. A player
  is not charged twice for the same match.
- Ledger with Due, Paid and All filters and totals; mark paid and undo.
- WhatsApp reminder; "Pay" button for your own fee.
- Overview tab shows the amount collected and outstanding.

### Phase 5: team grounds
- Saved grounds per team: name, address, map link, notes.
- A match venue can be a saved ground or a CricNation ground.
- "Directions" and "Share location".

## Done when

`flutter analyze` is clean, `flutter test` passes, the debug APK builds, and each
phase has been tried on the Emu_Pixel_6a emulator.

## Not included

Anything needing a backend: players replying from their own phones, real
invitations, payment confirmation, opponent requests between teams.
