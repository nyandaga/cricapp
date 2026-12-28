import '../../domain/stats.dart';
import '../models/match_performance.dart';
import '../models/player_profile.dart';
import '../models/team_member.dart';
import '../repositories/exceptions.dart';
import '../repositories/player_repository.dart';
import 'fake_store.dart';

class FakePlayerRepository implements PlayerRepository {
  FakePlayerRepository(this._s);
  final FakeStore _s;

  @override
  Future<PlayerProfile> getProfile(String userId, {required String name}) async {
    await _s.wait(0.5);
    final saved = _s.profiles[userId];
    if (saved != null) return saved;
    for (final t in _s.teams) {
      final m = t.memberById(userId);
      if (m != null) {
        return PlayerProfile(
          userId: userId,
          name: name,
          role: m.primaryRole,
          battingStyle: m.battingStyle,
          bowlingStyle: m.bowlingStyle,
        );
      }
    }
    return PlayerProfile(userId: userId, name: name);
  }

  @override
  Future<void> saveProfile(PlayerProfile profile) async {
    await _s.wait();
    _s.profiles[profile.userId] = profile;
    for (var i = 0; i < _s.teams.length; i++) {
      final t = _s.teams[i];
      if (t.memberById(profile.userId) == null) continue;
      _s.teams[i] = t.copyWith(members: [
        for (final m in t.members)
          if (m.userId == profile.userId)
            TeamMember(
              userId: m.userId,
              name: profile.name,
              role: m.role,
              primaryRole: profile.role,
              battingStyle: profile.battingStyle,
              bowlingStyle: profile.bowlingStyle,
              phone: m.phone,
              jersey: m.jersey,
            )
          else
            m,
      ]);
    }
  }

  @override
  Future<List<MatchPerformance>> getPerformances(String userId) async {
    await _s.wait(0.5);
    return _s.performances.where((p) => p.userId == userId).toList();
  }

  @override
  Future<List<MatchPerformance>> getMatchPerformances(String fixtureId) async {
    await _s.wait(0.5);
    return _s.performances.where((p) => p.fixtureId == fixtureId).toList();
  }

  @override
  Future<void> savePerformance(MatchPerformance performance) async {
    await _s.wait();
    final error = performanceError(performance);
    if (error != null) throw RuleViolationException(error);
    _s.performances
      ..removeWhere((p) =>
          p.fixtureId == performance.fixtureId &&
          p.userId == performance.userId)
      ..add(performance);
  }
}
