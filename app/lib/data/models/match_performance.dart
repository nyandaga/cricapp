/// One player's figures in one match. Bowling overs are kept as balls.
class MatchPerformance {
  const MatchPerformance({
    required this.fixtureId,
    required this.userId,
    this.batted = false,
    this.runs = 0,
    this.ballsFaced = 0,
    this.fours = 0,
    this.sixes = 0,
    this.notOut = false,
    this.ballsBowled = 0,
    this.maidens = 0,
    this.runsConceded = 0,
    this.wickets = 0,
    this.catches = 0,
    this.stumpings = 0,
    this.runOuts = 0,
  });

  final String fixtureId;
  final String userId;
  final bool batted;
  final int runs;
  final int ballsFaced;
  final int fours;
  final int sixes;
  final bool notOut;
  final int ballsBowled;
  final int maidens;
  final int runsConceded;
  final int wickets;
  final int catches;
  final int stumpings;
  final int runOuts;

  /// Wides and no balls alone still count as having bowled.
  bool get bowled => ballsBowled > 0 || runsConceded > 0 || wickets > 0;
}
