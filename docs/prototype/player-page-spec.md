# Player page

Added 2026-12-28. Extends `prototype-brief.md` and `team-features-spec.md`.
Branch: `prototype/nandu-lovable-features`. Same prototype rules apply.

## Landing page

The Home tab becomes the player page: a header and three tabs.

- **Header:** photo (or initial), name, role, age, batting and bowling style and
  primary team, on a background in the primary team's colours.
- A prompt asks for a photo and a primary team until both are set.
- **Overview:** upcoming matches from all the player's teams, next ground booking,
  "Book a ground", the player's teams and recommended grounds. No career summary
  and no recent matches.
- **Stats:** batting, bowling and fielding totals, filtered by format, year, team,
  opponent and ground.
- **Records:** personal bests and milestones, and leaders of the primary team.

Stats and records start empty. No sample figures are seeded.

## Player details

Name (required), age, playing role, batting style, bowling style, photo (gallery
or camera) and primary team. Name, role and styles also update the player's entry
in every squad. Teams are listed from the team data.

## Team logo and colours

A team can have a logo and a main and accent colour. Uploading a logo picks the
main colour from it; a captain or vice-captain can change both.

## Where figures come from

From the match page, once the match has started (not for declined matches):

- A captain or vice-captain sets the result and enters anyone's figures.
- A player enters their own.
- Batting: runs, balls, fours, sixes, not out. Bowling: overs, maidens, runs,
  wickets. Fielding: catches, stumpings, run outs.

Figures are self-reported. Removing a player from a squad keeps their past
figures; deleting a match removes its figures.

## Calculations

- Batting average = runs / dismissals. Strike rate = 100 × runs / balls.
- Bowling average = runs / wickets. Economy = runs per 6 balls. Strike rate =
  balls / wickets.
- Overs are typed as `3.4` (3 overs, 4 balls) and stored as balls.
- A value with a zero divisor shows as "–".

## Not included

Ball-by-ball scoring, syncing between phones, verified statistics.
