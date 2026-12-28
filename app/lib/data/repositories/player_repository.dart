import '../models/match_performance.dart';
import '../models/player_profile.dart';

abstract class PlayerRepository {
  /// Falls back to what the player's squad entries say.
  Future<PlayerProfile> getProfile(String userId, {required String name});

  /// Also updates the player's name, role and styles in every squad.
  Future<void> saveProfile(PlayerProfile profile);

  Future<List<MatchPerformance>> getPerformances(String userId);
  Future<List<MatchPerformance>> getMatchPerformances(String fixtureId);

  /// Replaces any figures this player already has for the match.
  Future<void> savePerformance(MatchPerformance performance);
}
