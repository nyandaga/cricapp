import '../models/playing_xi.dart';
import '../models/team.dart';
import '../models/team_ground.dart';
import '../models/team_member.dart';

abstract class TeamRepository {
  Future<List<Team>> getTeamsForUser(String userId);
  Future<Team> getTeam(String id);
  Future<Team> createTeam({
    required String name,
    required String homeArea,
    required String captainId,
    required String captainName,
    String captainPhone = '',
    String shortName = '',
    String upiId = '',
    String upiPayeeName = '',
  });

  Future<Team> updateTeam(Team team);

  /// Adds the user to the team with this code. Throws
  /// [RuleViolationException] for an unknown code or an existing member.
  Future<Team> joinTeam(
    String code, {
    required String userId,
    required String name,
    required String phone,
  });

  /// Invites a player by name + phone.
  Future<Team> addMember(
    String teamId, {
    required String name,
    required PlayerRole role,
    String phone = '',
    int? jersey,
  });

  /// Removes a player and takes them out of lineups. The captain cannot be
  /// removed.
  Future<Team> removeMember(String teamId, String userId);
  Future<List<TeamGround>> getGrounds(String teamId);

  /// Stores [ground] under a new id.
  Future<void> addGround(TeamGround ground);
  Future<void> removeGround(String groundId);

  Future<PlayingXi> getPlayingXi(String teamId);

  /// The XI saved for one match, if any.
  Future<PlayingXi?> getMatchXi(String fixtureId);

  /// Saves the default XI, or the match XI when `xi.fixtureId` is set.
  Future<void> savePlayingXi(PlayingXi xi);
}
