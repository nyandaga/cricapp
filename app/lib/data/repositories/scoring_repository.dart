import '../models/match_performance.dart';
import '../models/match_scoring.dart';

abstract class ScoringRepository {
  Future<MatchScoring?> getScoring(String fixtureId);

  /// Saves the ball-by-ball record. [figures] are our players' totals once the
  /// match is finished; they replace whatever was typed in for it.
  Future<void> saveScoring(MatchScoring scoring,
      {List<MatchPerformance>? figures});

  Future<void> deleteScoring(String fixtureId);
}
