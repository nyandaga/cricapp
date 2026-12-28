import '../models/match_performance.dart';
import '../models/match_scoring.dart';
import '../repositories/scoring_repository.dart';
import 'fake_store.dart';

/// No artificial delay: a scorer records a ball every few seconds.
class FakeScoringRepository implements ScoringRepository {
  FakeScoringRepository(this._s);
  final FakeStore _s;

  @override
  Future<MatchScoring?> getScoring(String fixtureId) async =>
      _s.scorings[fixtureId];

  @override
  Future<void> saveScoring(MatchScoring scoring,
      {List<MatchPerformance>? figures}) async {
    final id = scoring.fixtureId;
    _s.scorings[id] = scoring;
    if (figures != null) {
      _s.performances
        ..removeWhere((p) => p.fixtureId == id)
        ..addAll(figures);
    }
  }

  @override
  Future<void> deleteScoring(String fixtureId) async {
    _s.scorings.remove(fixtureId);
  }
}
