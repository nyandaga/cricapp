# Ball-by-ball scoring

Added 2026-12-28. Extends `team-features-spec.md` and `player-page-spec.md`.
Modelled on the flow of common scoring apps; CricNation's own design.

## Screens

- **Match page:** "Start scoring" (captain or vice-captain), then "View scorecard".
- **Set up:** overs, our players, opponent names, toss winner and decision.
- **Scorer:** one button per ball, plus undo and corrections.
- **Match centre**, three tabs:
  - Summary: score, run rate, projected score or target and required rate, both
    batters, bowler, this over, partnership, last wicket.
  - Scorecard: batting with dismissals, extras, bowling, fall of wickets,
    partnerships.
  - Commentary: every ball, newest first, with an end-of-over line.

## Rules

- Wide or no ball: one run plus any taken, and the ball is bowled again.
- A wide is not a ball faced; a no ball is.
- Byes and leg byes are not charged to the bowler.
- A no ball gives a free hit, which a wide does not use up. On it only run out,
  obstructing the field and hit the ball twice are possible.
- Retired hurt is not a wicket and the batter may return.
- An innings ends when all out, the overs are done, the target is reached or the
  scorer ends it. All out is one fewer wicket than the players a side.
- When the match ends, the result is set and our players' figures replace any
  typed in. Undoing back into the match removes them again.

## Editing a ball

- Any ball of the current over can be changed (runs, wide, no ball, byes, leg
  byes, wicket, area) or removed. A finished over counts as current until the
  next bowler is chosen.
- A batter who came in for a wicket that is edited away is ignored. Adding a
  wicket asks who came in.
- A change is refused if later balls could not then have happened.

## After the match

**Done** opens the match centre. The captain or vice-captain sees **Correct
score** there, which reopens the scorer: undo or edit balls, and the result and
player figures follow.

## Where the ball went

After runs off the bat, or a catch, the scorer may tap one of eight areas (long
off, cover, point, third man, fine leg, square leg, mid-wicket, long on),
mirrored for left-handers. The commentary line gains, for example, "through
cover to the boundary". Opponents are assumed right-handed.

## Stored data

Only the events are stored; the score is replayed from them
(`lib/domain/scoring.dart`). They are saved on the phone with the rest of the
data (`lib/data/local/`).

## Not included

Syncing to other phones, DLS, super overs,
powerplays, bowler over limits, wagon wheel and charts.
