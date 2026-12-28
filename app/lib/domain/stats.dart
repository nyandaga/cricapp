import '../data/models/fixture.dart';
import '../data/models/match_performance.dart';

/// A performance with the match it was made in.
class StatLine {
  const StatLine(this.performance, this.fixture);

  final MatchPerformance performance;
  final Fixture fixture;
}

/// Null fields mean "all".
class StatFilter {
  const StatFilter({
    this.format,
    this.year,
    this.teamId,
    this.opponent,
    this.venue,
  });

  final String? format;
  final int? year;
  final String? teamId;
  final String? opponent;
  final String? venue;

  bool matches(Fixture f) =>
      (format == null || f.format == format) &&
      (year == null || f.startAt.year == year) &&
      (teamId == null || f.teamId == teamId) &&
      (opponent == null || f.opponent == opponent) &&
      (venue == null || f.venueName == venue);
}

double? _ratio(num top, num bottom) => bottom == 0 ? null : top / bottom;

/// Totals over a set of matches. Averages are null when they cannot be worked out.
class CareerStats {
  CareerStats(Iterable<StatLine> lines) {
    for (final line in lines) {
      final p = line.performance;
      matches++;
      if (line.fixture.result == MatchResult.won) won++;
      if (p.batted) {
        innings++;
        runs += p.runs;
        ballsFaced += p.ballsFaced;
        fours += p.fours;
        sixes += p.sixes;
        if (p.notOut) notOuts++;
        if (p.runs >= 100) {
          hundreds++;
        } else if (p.runs >= 50) {
          fifties++;
        }
        if (p.runs == 0 && !p.notOut) ducks++;
        // A not out beats a dismissal on the same score.
        if (highest == null ||
            p.runs > highest!.performance.runs ||
            (p.runs == highest!.performance.runs && p.notOut)) {
          highest = line;
        }
      }
      if (p.bowled) {
        bowlingInnings++;
        ballsBowled += p.ballsBowled;
        maidens += p.maidens;
        runsConceded += p.runsConceded;
        wickets += p.wickets;
        if (p.wickets >= 5) fiveWickets++;
        final b = bestBowling?.performance;
        if (b == null ||
            p.wickets > b.wickets ||
            (p.wickets == b.wickets && p.runsConceded < b.runsConceded)) {
          bestBowling = line;
        }
      }
      catches += p.catches;
      stumpings += p.stumpings;
      runOuts += p.runOuts;
    }
  }

  int matches = 0, won = 0;
  int innings = 0, notOuts = 0, runs = 0, ballsFaced = 0;
  int fours = 0, sixes = 0, fifties = 0, hundreds = 0, ducks = 0;
  int bowlingInnings = 0, ballsBowled = 0, maidens = 0;
  int runsConceded = 0, wickets = 0, fiveWickets = 0;
  int catches = 0, stumpings = 0, runOuts = 0;
  StatLine? highest;
  StatLine? bestBowling;

  double? get battingAverage => _ratio(runs, innings - notOuts);
  double? get battingStrikeRate => _ratio(runs * 100, ballsFaced);
  double? get bowlingAverage => _ratio(runsConceded, wickets);
  double? get economy => _ratio(runsConceded * 6, ballsBowled);
  double? get bowlingStrikeRate => _ratio(ballsBowled, wickets);
}

String formatRatio(double? value) => value?.toStringAsFixed(2) ?? '–';

String formatScore(MatchPerformance p) => '${p.runs}${p.notOut ? '*' : ''}';

String formatBowling(MatchPerformance p) => '${p.wickets}/${p.runsConceded}';

/// 22 balls -> "3.4".
String formatOvers(int balls) => '${balls ~/ 6}.${balls % 6}';

/// "3.4" -> 22 balls. Empty is zero; null if it is not a valid overs figure.
int? parseOvers(String text) {
  final t = text.trim();
  if (t.isEmpty) return 0;
  final m = RegExp(r'^(\d{1,3})(?:\.([0-5]))?$').firstMatch(t);
  if (m == null) return null;
  return int.parse(m[1]!) * 6 + int.parse(m[2] ?? '0');
}

/// Why these figures cannot be right, or null.
String? performanceError(MatchPerformance p) {
  if (p.fours * 4 + p.sixes * 6 > p.runs) {
    return 'Fours and sixes add up to more than the runs.';
  }
  if (p.wickets > 10) return 'A bowler cannot take more than 10 wickets.';
  if (p.ballsBowled == 0 && (p.wickets > 0 || p.runsConceded > 0 || p.maidens > 0)) {
    return 'Enter the overs bowled.';
  }
  if (p.wickets > p.ballsBowled) return 'More wickets than balls bowled.';
  if (p.maidens > p.ballsBowled ~/ 6) return 'More maidens than full overs.';
  return null;
}

/// Figures can be entered once a match that was not declined has started.
bool canRecordFigures(Fixture f, DateTime now) =>
    f.status != FixtureStatus.declined && !f.startAt.isAfter(now);
