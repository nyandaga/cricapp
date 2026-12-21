import '../models/playing_xi.dart';
import '../models/team.dart';
import '../models/team_member.dart';
import '../repositories/exceptions.dart';
import '../repositories/team_repository.dart';
import 'fake_store.dart';

class FakeTeamRepository implements TeamRepository {
  FakeTeamRepository(this._s);
  final FakeStore _s;

  @override
  Future<List<Team>> getTeamsForUser(String userId) async {
    await _s.wait();
    return _s.teams.where((t) => t.memberById(userId) != null).toList();
  }

  @override
  Future<Team> getTeam(String id) async {
    await _s.wait(0.5);
    return _s.teams.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const NotFoundException('Team'),
    );
  }

  @override
  Future<Team> createTeam({
    required String name,
    required String homeArea,
    required String captainId,
    required String captainName,
  }) async {
    await _s.wait();
    final team = Team(
      id: _s.nextId('team'),
      name: name,
      captainId: captainId,
      homeArea: homeArea,
      members: [
        TeamMember(
          userId: captainId,
          name: captainName,
          role: TeamRole.captain,
          primaryRole: PlayerRole.allRounder,
        ),
      ],
    );
    _s.teams.add(team);
    return team;
  }

  @override
  Future<Team> addMember(String teamId,
      {required String name, required PlayerRole role}) async {
    await _s.wait();
    final i = _s.teams.indexWhere((t) => t.id == teamId);
    if (i < 0) throw const NotFoundException('Team');
    final t = _s.teams[i];
    final member = TeamMember(
      userId: _s.nextId('user'),
      name: name,
      role: TeamRole.player,
      primaryRole: role,
    );
    return _s.teams[i] = t.copyWith(members: [...t.members, member]);
  }

  @override
  Future<PlayingXi> getPlayingXi(String teamId) async {
    await _s.wait(0.5);
    return _s.playingXis[teamId] ?? PlayingXi(teamId: teamId, entries: const []);
  }

  @override
  Future<void> savePlayingXi(PlayingXi xi) async {
    await _s.wait();
    final starters = xi.entries.where((e) => !e.isSubstitute).toList();
    final subs = xi.entries.where((e) => e.isSubstitute).toList();
    if (starters.length != 11) {
      throw const RuleViolationException('Exactly 11 starters are required.');
    }
    if (subs.length > 4) {
      throw const RuleViolationException('At most 4 substitutes are allowed.');
    }
    if (starters.where((e) => e.isCaptain).length != 1) {
      throw const RuleViolationException('Pick exactly one captain.');
    }
    if (starters.where((e) => e.isKeeper).length != 1) {
      throw const RuleViolationException('Pick exactly one wicket-keeper.');
    }
    _s.playingXis[xi.teamId] = xi;
  }
}
