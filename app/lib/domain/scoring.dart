import '../data/models/fixture.dart';
import '../data/models/match_performance.dart';
import '../data/models/match_scoring.dart';
import 'stats.dart';

class BatterCard {
  BatterCard(this.id);

  final String id;
  int runs = 0, balls = 0, fours = 0, sixes = 0;

  /// Null while not out.
  String? dismissal;
  bool retiredHurt = false;

  bool get isOut => dismissal != null;
}

class BowlerCard {
  BowlerCard(this.id);

  final String id;
  int balls = 0, runs = 0, wickets = 0, maidens = 0, wides = 0, noBalls = 0;
}

class FallOfWicket {
  const FallOfWicket(this.number, this.score, this.balls, this.batterId);

  final int number;
  final int score;
  final int balls;
  final String batterId;
}

class Partnership {
  Partnership(this.first, this.second);

  final String first;
  final String second;
  int runs = 0, balls = 0;
}

/// One line of commentary; [ball] is null for notes between balls.
class CommentLine {
  const CommentLine(this.text, {this.ball, this.badge});

  final String text;
  final String? ball;
  final String? badge;
}

/// An innings worked out from its events.
class InningsState {
  int total = 0, wickets = 0, legalBalls = 0;
  int wides = 0, noBalls = 0, byes = 0, legByes = 0, penalties = 0;

  /// In the order they came in / first bowled.
  final Map<String, BatterCard> batters = {};
  final Map<String, BowlerCard> bowlers = {};

  String? strikerId;
  String? nonStrikerId;
  String? bowlerId;

  /// Who may not bowl the next over.
  String? previousBowlerId;
  bool freeHit = false;
  bool ended = false;

  /// Balls of the current over, and where each is in the events. A finished
  /// over stays here until the next bowler is chosen.
  final List<String> thisOver = [];
  final List<int> thisOverEvents = [];

  /// Balls the events hold that could not have been bowled as recorded.
  int invalid = 0;
  final List<FallOfWicket> fallOfWickets = [];
  final List<Partnership> partnerships = [];
  final List<CommentLine> commentary = [];
  final Map<String, int> catches = {}, stumpings = {}, runOuts = {};

  bool complete = false;

  int get extras => wides + noBalls + byes + legByes + penalties;

  double? get runRate => legalBalls == 0 ? null : total * 6 / legalBalls;

  /// The partnership now at the crease.
  Partnership? get partnership {
    final p = partnerships.lastOrNull;
    final at = {strikerId, nonStrikerId};
    return p != null && at.contains(p.first) && at.contains(p.second)
        ? p
        : null;
  }
}

/// Which wickets are possible on this kind of ball.
List<WicketType> wicketsAllowed(BallKind kind, {required bool freeHit}) {
  const onNoBall = [
    WicketType.runOut,
    WicketType.obstructing,
    WicketType.hitTwice,
  ];
  if (kind == BallKind.noBall) return onNoBall;
  if (kind == BallKind.wide) {
    return freeHit
        ? const [WicketType.runOut, WicketType.obstructing]
        : const [
            WicketType.runOut,
            WicketType.stumped,
            WicketType.hitWicket,
            WicketType.obstructing,
          ];
  }
  return freeHit ? onNoBall : WicketType.values;
}

bool bowlerGetsWicket(WicketType type) => const {
  WicketType.bowled,
  WicketType.caught,
  WicketType.lbw,
  WicketType.stumped,
  WicketType.hitWicket,
}.contains(type);

/// Short label for a ball, e.g. "4", "Wd+2", "W".
String ballLabel(Delivery d) {
  final parts = <String>[
    switch (d.kind) {
      BallKind.wide => d.runs == 0 ? 'Wd' : 'Wd+${d.runs}',
      BallKind.noBall => d.runs == 0 ? 'Nb' : 'Nb+${d.runs}',
      BallKind.fair => switch (d.runKind) {
        RunKind.bat => d.wicket != null && d.runs == 0 ? '' : '${d.runs}',
        RunKind.bye => '${d.runs}b',
        RunKind.legBye => '${d.runs}lb',
      },
    },
    if (d.wicket != null) 'W',
  ];
  return parts.where((p) => p.isNotEmpty).join(' ');
}

/// "through cover", "over long on" and so on.
String areaPhrase(Delivery d) {
  final area = d.area;
  if (area == null) return '';
  final offBat = d.runKind == RunKind.bat && d.kind != BallKind.wide;
  return switch (d.wicket?.type) {
    WicketType.caught => 'in the air to ${area.label}',
    _ when offBat && d.runs == 6 => 'over ${area.label}',
    _ when offBat && d.runs == 4 => 'through ${area.label} to the boundary',
    _ => 'towards ${area.label}',
  };
}

String _ballText(Delivery d) {
  final runs = switch (d.runs) {
    0 => 'no run',
    1 => '1 run',
    4 when d.runKind == RunKind.bat => 'FOUR',
    6 when d.runKind == RunKind.bat => 'SIX',
    _ => '${d.runs} runs',
  };
  final from = switch (d.runKind) {
    RunKind.bat => '',
    RunKind.bye => ' (byes)',
    RunKind.legBye => ' (leg byes)',
  };
  final more = d.runs == 0 ? '' : ', $runs$from';
  return switch (d.kind) {
    BallKind.wide => 'wide$more',
    BallKind.noBall => 'no ball$more',
    BallKind.fair => '$runs$from',
  };
}

String _dismissal(Wicket w, String bowler, String? fielder) {
  final by = fielder ?? '';
  return switch (w.type) {
    WicketType.bowled => 'b $bowler',
    WicketType.lbw => 'lbw b $bowler',
    WicketType.caught =>
      fielder == bowler ? 'c & b $bowler' : 'c $by b $bowler',
    WicketType.stumped => 'st $by b $bowler',
    WicketType.hitWicket => 'hit wicket b $bowler',
    WicketType.runOut => fielder == null ? 'run out' : 'run out ($by)',
    WicketType.obstructing => 'obstructing the field',
    WicketType.hitTwice => 'hit the ball twice',
  };
}

InningsState replayInnings(MatchScoring m, int index, {int? target}) {
  final batting = m.homeBats(index) ? m.home : m.away;
  final names = {
    for (final p in [...m.home, ...m.away]) p.id: p.name,
  };
  String name(String? id) => names[id] ?? 'Unknown';
  final s = InningsState();
  // Bowler-charged runs in the current over, and who bowled its balls.
  var overConceded = 0;
  var overRuns = 0;
  final overBowlers = <String>{};

  BatterCard batter(String id) =>
      s.batters.putIfAbsent(id, () => BatterCard(id));

  void startPartnership() {
    final a = s.strikerId, b = s.nonStrikerId;
    if (a == null || b == null || s.partnership != null) return;
    s.partnerships.add(Partnership(a, b));
  }

  void swap() {
    final a = s.strikerId;
    s.strikerId = s.nonStrikerId;
    s.nonStrikerId = a;
  }

  void leaveCrease(String id) {
    if (s.strikerId == id) s.strikerId = null;
    if (s.nonStrikerId == id) s.nonStrikerId = null;
  }

  void fall(String id) {
    s.wickets++;
    s.fallOfWickets.add(FallOfWicket(s.wickets, s.total, s.legalBalls, id));
  }

  // Takes the named end if free, else the other: after a ball is edited the
  // ends may not be where they were when the batter came in.
  void comeIn(String id, {required bool onStrike}) {
    final there = s.strikerId == id || s.nonStrikerId == id;
    if (there || (s.batters[id]?.isOut ?? false)) return;
    if (s.strikerId != null && s.nonStrikerId != null) return;
    batter(id).retiredHurt = false;
    if ((onStrike && s.strikerId == null) || s.nonStrikerId != null) {
      s.strikerId = id;
    } else {
      s.nonStrikerId = id;
    }
    startPartnership();
  }

  var overDone = false;
  final events = m.innings[index];
  for (var at = 0; at < events.length; at++) {
    final e = events[at];
    switch (e) {
      case SetStriker(:final playerId):
        comeIn(playerId, onStrike: true);
      case SetNonStriker(:final playerId):
        comeIn(playerId, onStrike: false);
      case SetBowler(:final playerId):
        s.bowlerId = playerId;
        if (overDone) {
          s.thisOver.clear();
          s.thisOverEvents.clear();
          overDone = false;
        }
      case SwapStrike():
        swap();
      case Retire(:final playerId, :final out):
        final card = batter(playerId);
        if (out) {
          card.dismissal = 'retired out';
          fall(playerId);
        } else {
          card.retiredHurt = true;
        }
        leaveCrease(playerId);
        s.commentary.add(
          CommentLine(
            '${name(playerId)} retired ${out ? 'out' : 'hurt'}',
            badge: out ? 'W' : null,
          ),
        );
      case Penalty(:final runs):
        s.total += runs;
        s.penalties += runs;
        s.commentary.add(CommentLine('$runs penalty runs'));
      case EndInnings():
        s.ended = true;
      case final Delivery d:
        final strikerId = s.strikerId, bowlerId = s.bowlerId;
        if (strikerId == null || s.nonStrikerId == null || bowlerId == null) {
          s.invalid++;
          continue;
        }
        // No ball can follow the end of an innings.
        if (s.ended ||
            s.legalBalls >= m.overs * 6 ||
            (target != null && s.total >= target)) {
          s.invalid++;
        }
        if (d.wicket != null &&
            !wicketsAllowed(d.kind, freeHit: s.freeHit)
                .contains(d.wicket!.type)) {
          s.invalid++;
        }
        final striker = batter(strikerId);
        final bowler = s.bowlers.putIfAbsent(
          bowlerId,
          () => BowlerCard(bowlerId),
        );
        final legal = d.kind == BallKind.fair;
        final penalty = legal ? 0 : 1;
        final offBat = d.kind != BallKind.wide && d.runKind == RunKind.bat;
        final total = d.runs + penalty;
        final charged =
            penalty + (d.kind == BallKind.wide || offBat ? d.runs : 0);
        final label = '${s.legalBalls ~/ 6}.${s.legalBalls % 6 + 1}';

        s.total += total;
        overRuns += total;
        overConceded += charged;
        overBowlers.add(bowlerId);
        bowler.runs += charged;
        if (d.kind == BallKind.wide) {
          s.wides += total;
          bowler.wides += total;
        } else {
          striker.balls++;
          if (d.kind == BallKind.noBall) {
            s.noBalls += 1;
            bowler.noBalls++;
          }
          if (offBat) {
            striker.runs += d.runs;
            if (d.runs == 4) striker.fours++;
            if (d.runs == 6) striker.sixes++;
          } else if (d.runKind == RunKind.bye) {
            s.byes += d.runs;
          } else {
            s.legByes += d.runs;
          }
        }
        final stand = s.partnership;
        if (stand != null) {
          stand.runs += total;
          if (d.kind != BallKind.wide) stand.balls++;
        }
        if (legal) {
          s.legalBalls++;
          bowler.balls++;
        }
        s.thisOver.add(ballLabel(d));
        s.thisOverEvents.add(at);
        // A wide does not use up a free hit.
        if (d.kind != BallKind.wide) s.freeHit = d.kind == BallKind.noBall;

        if (d.runs.isOdd) swap();
        final w = d.wicket;
        final where = areaPhrase(d);
        var text = '${name(bowlerId)} to ${name(strikerId)}, ${_ballText(d)}'
            '${where.isEmpty ? '' : ', $where'}';
        if (w != null) {
          final fielder = w.fielderId == null ? null : name(w.fielderId);
          // Only a run out or obstruction can take the batter at either end;
          // otherwise it is whoever faced, even if an edit changed who that is.
          final eitherEnd = w.type == WicketType.runOut ||
              w.type == WicketType.obstructing;
          final outId = eitherEnd &&
                  (w.outId == s.strikerId || w.outId == s.nonStrikerId)
              ? w.outId
              : strikerId;
          final card = batter(outId);
          card.dismissal = _dismissal(w, name(bowlerId), fielder);
          if (bowlerGetsWicket(w.type)) bowler.wickets++;
          final by = w.type == WicketType.caught && w.fielderId == null
              ? null
              : w.fielderId;
          if (by != null) {
            final tally = switch (w.type) {
              WicketType.caught => s.catches,
              WicketType.stumped => s.stumpings,
              WicketType.runOut => s.runOuts,
              _ => null,
            };
            tally?[by] = (tally[by] ?? 0) + 1;
          }
          fall(outId);
          leaveCrease(outId);
          text += '. OUT! ${name(outId)} ${card.dismissal}';
        }
        s.commentary.add(
          CommentLine(
            text,
            ball: label,
            badge: w != null
                ? 'W'
                : offBat && (d.runs == 4 || d.runs == 6)
                ? '${d.runs}'
                : null,
          ),
        );

        if (legal && s.legalBalls % 6 == 0) {
          if (overConceded == 0 && overBowlers.length == 1) bowler.maidens++;
          s.commentary.add(
            CommentLine(
              'End of over ${s.legalBalls ~/ 6}: $overRuns runs, '
              '${s.total}/${s.wickets}',
            ),
          );
          overConceded = 0;
          overRuns = 0;
          overBowlers.clear();
          overDone = true;
          s.previousBowlerId = bowlerId;
          s.bowlerId = null;
          swap();
        }
    }
  }

  s.complete =
      s.ended ||
      s.wickets >= batting.length - 1 ||
      s.legalBalls >= m.overs * 6 ||
      (target != null && s.total >= target);
  return s;
}

/// The score of a whole match.
class MatchState {
  MatchState(MatchScoring m) {
    innings.add(replayInnings(m, 0));
    if (m.innings.length > 1) {
      innings.add(replayInnings(m, 1, target: target));
    }
  }

  final List<InningsState> innings = [];

  InningsState get current => innings.last;
  int get target => innings.first.total + 1;
  bool get atBreak => innings.length == 1 && innings.first.complete;
  bool get finished => innings.length == 2 && innings.last.complete;
}

/// The outcome for our team and the words for it; null until it is over.
({MatchResult result, String text})? matchResult(
  MatchScoring m,
  MatchState state, {
  required String homeName,
  required String awayName,
}) {
  if (!state.finished) return null;
  final first = state.innings[0], second = state.innings[1];
  if (second.total == first.total) {
    return (result: MatchResult.tied, text: 'Match tied');
  }
  final chased = second.total > first.total;
  // The side batting second is us if we did not bat first.
  final homeWon = chased != m.homeBatsFirst;
  final winner = homeWon ? homeName : awayName;
  final batting = m.homeBats(1) ? m.home : m.away;
  final margin = chased
      ? batting.length - 1 - second.wickets
      : first.total - second.total;
  final unit = chased ? 'wicket' : 'run';
  return (
    result: homeWon ? MatchResult.won : MatchResult.lost,
    text: '$winner won by $margin $unit${margin == 1 ? '' : 's'}',
  );
}

/// Runs an over needed to reach [target].
double? requiredRate(MatchScoring m, InningsState s, int target) {
  final left = m.overs * 6 - s.legalBalls;
  return left <= 0 ? null : (target - s.total) * 6 / left;
}

/// Our players' figures from a scored match.
List<MatchPerformance> performancesFrom(MatchScoring m, MatchState state) => [
  for (final p in m.home)
    () {
      BatterCard? bat;
      BowlerCard? bowl;
      var catches = 0, stumpings = 0, runOuts = 0;
      for (final s in state.innings) {
        bat ??= s.batters[p.id];
        bowl ??= s.bowlers[p.id];
        catches += s.catches[p.id] ?? 0;
        stumpings += s.stumpings[p.id] ?? 0;
        runOuts += s.runOuts[p.id] ?? 0;
      }
      return MatchPerformance(
        fixtureId: m.fixtureId,
        userId: p.id,
        batted: bat != null,
        runs: bat?.runs ?? 0,
        ballsFaced: bat?.balls ?? 0,
        fours: bat?.fours ?? 0,
        sixes: bat?.sixes ?? 0,
        notOut: bat != null && !bat.isOut,
        ballsBowled: bowl?.balls ?? 0,
        maidens: bowl?.maidens ?? 0,
        runsConceded: bowl?.runs ?? 0,
        wickets: bowl?.wickets ?? 0,
        catches: catches,
        stumpings: stumpings,
        runOuts: runOuts,
      );
    }(),
];

/// Takes back the last ball (or retirement, penalty or closed innings) along
/// with any choices made after it.
MatchScoring undoLast(MatchScoring m) {
  final innings = [
    for (final i in m.innings) [...i],
  ];
  // A second innings with nothing in it goes first.
  if (innings.length > 1 && innings.last.isEmpty) {
    innings.removeLast();
    return m.copyWith(innings: innings);
  }
  final events = innings.last;
  final i = events.lastIndexWhere(
    (e) => e is Delivery || e is Retire || e is Penalty || e is EndInnings,
  );
  if (i >= 0) {
    events.removeRange(i, events.length);
  } else if (events.isNotEmpty) {
    events.removeLast();
  }
  return m.copyWith(innings: innings);
}

MatchScoring addEvents(MatchScoring m, List<ScoreEvent> events) => m.copyWith(
  innings: [
    ...m.innings.sublist(0, m.innings.length - 1),
    [...m.innings.last, ...events],
  ],
);

/// Changes the ball at [at] in the current innings, or removes it when [ball]
/// is null. [newBatter] comes in after it, for a wicket added by the change.
/// Returns null if later balls would no longer make sense.
MatchScoring? editBall(MatchScoring m, int at, Delivery? ball,
    {String? newBatter}) {
  final events = [...m.innings.last];
  if (ball == null) {
    events.removeAt(at);
  } else {
    events[at] = ball;
    if (newBatter != null) events.insert(at + 1, SetStriker(newBatter));
  }
  final next = m.copyWith(
      innings: [...m.innings.sublist(0, m.innings.length - 1), events]);
  return MatchState(next).current.invalid == 0 ? next : null;
}

/// The score just before the event at [at] of the current innings.
InningsState stateBefore(MatchScoring m, int at) => MatchState(m.copyWith(
      innings: [
        ...m.innings.sublist(0, m.innings.length - 1),
        m.innings.last.sublist(0, at),
      ],
    )).current;

/// "124/5 (18.2)".
String scoreText(InningsState s) =>
    '${s.total}/${s.wickets} (${formatOvers(s.legalBalls)})';
