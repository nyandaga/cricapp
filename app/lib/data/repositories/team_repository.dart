import '../models/playing_xi.dart';
import '../models/team.dart';
import '../models/team_member.dart';

abstract class TeamRepository {
  Future<List<Team>> getTeamsForUser(String userId);
  Future<Team> getTeam(String id);
  Future<Team> createTeam({
    required String name,
    required String homeArea,
    required String captainId,
    required String captainName,
  });

  /// Invites a player by name + phone. The phone is not kept on the team.
  Future<Team> addMember(String teamId, {required String name, required PlayerRole role});
  Future<PlayingXi> getPlayingXi(String teamId);
  Future<void> savePlayingXi(PlayingXi xi);
}
