/// Ball-by-ball record of one match. The score is never stored: it is worked
/// out from the events, so that undo is just removing them.
class ScorePlayer {
  const ScorePlayer(this.id, this.name, {this.leftHanded = false});

  final bool leftHanded;

  final String id;
  final String name;
}

enum BallKind { fair, wide, noBall }

/// Where the runs on a ball came from.
enum RunKind { bat, bye, legBye }

enum WicketType {
  bowled('Bowled'),
  caught('Caught'),
  lbw('LBW'),
  runOut('Run out'),
  stumped('Stumped'),
  hitWicket('Hit wicket'),
  obstructing('Obstructing the field'),
  hitTwice('Hit the ball twice');

  const WicketType(this.label);
  final String label;
}

class Wicket {
  const Wicket(this.type, this.outId, {this.fielderId});

  final WicketType type;
  final String outId;
  final String? fielderId;
}

/// Where a hit ball went, clockwise from long off with the bowler at the top and
/// a right-hander at the crease. Mirrored for a left-hander.
enum FieldArea {
  longOff('long off'),
  cover('cover'),
  point('point'),
  thirdMan('third man'),
  fineLeg('fine leg'),
  squareLeg('square leg'),
  midWicket('mid-wicket'),
  longOn('long on');

  const FieldArea(this.label);
  final String label;
}

sealed class ScoreEvent {
  const ScoreEvent();
}

class SetStriker extends ScoreEvent {
  const SetStriker(this.playerId);
  final String playerId;
}

class SetNonStriker extends ScoreEvent {
  const SetNonStriker(this.playerId);
  final String playerId;
}

class SetBowler extends ScoreEvent {
  const SetBowler(this.playerId);
  final String playerId;
}

class SwapStrike extends ScoreEvent {
  const SwapStrike();
}

/// [out] retires the batter for good; otherwise they may return.
class Retire extends ScoreEvent {
  const Retire(this.playerId, {required this.out});
  final String playerId;
  final bool out;
}

class Penalty extends ScoreEvent {
  const Penalty(this.runs);
  final int runs;
}

class EndInnings extends ScoreEvent {
  const EndInnings();
}

class Delivery extends ScoreEvent {
  const Delivery({
    this.runs = 0,
    this.kind = BallKind.fair,
    this.runKind = RunKind.bat,
    this.wicket,
    this.area,
  });

  /// Runs hit or run, not counting the run for a wide or no ball.
  final int runs;
  final BallKind kind;
  final RunKind runKind;
  final Wicket? wicket;
  final FieldArea? area;

  Delivery withArea(FieldArea? value) => Delivery(
      runs: runs, kind: kind, runKind: runKind, wicket: wicket, area: value);
}

class MatchScoring {
  const MatchScoring({
    required this.fixtureId,
    required this.overs,
    required this.home,
    required this.away,
    required this.homeWonToss,
    required this.tossWinnerBats,
    this.innings = const [[]],
  });

  final String fixtureId;
  final int overs;

  /// Our team, and the opponents.
  final List<ScorePlayer> home;
  final List<ScorePlayer> away;
  final bool homeWonToss;
  final bool tossWinnerBats;

  /// One list of events per innings started.
  final List<List<ScoreEvent>> innings;

  bool get homeBatsFirst => homeWonToss == tossWinnerBats;

  bool homeBats(int inningsIndex) =>
      inningsIndex == 0 ? homeBatsFirst : !homeBatsFirst;

  MatchScoring copyWith({int? overs, List<List<ScoreEvent>>? innings}) =>
      MatchScoring(
        fixtureId: fixtureId,
        overs: overs ?? this.overs,
        home: home,
        away: away,
        homeWonToss: homeWonToss,
        tossWinnerBats: tossWinnerBats,
        innings: innings ?? this.innings,
      );
}
