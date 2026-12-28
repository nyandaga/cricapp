import '../../domain/team_rules.dart';
import '../models/playing_xi.dart';
import '../models/team.dart';
import '../models/team_ground.dart';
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
    String captainPhone = '',
    String shortName = '',
    String upiId = '',
    String upiPayeeName = '',
  }) async {
    await _s.wait();
    final team = Team(
      id: _s.nextId('team'),
      name: name,
      captainId: captainId,
      homeArea: homeArea,
      shortName: shortName.isEmpty ? suggestShortName(name) : shortName,
      upiId: upiId,
      upiPayeeName: upiPayeeName,
      joinCode: newJoinCode(_s.teams.map((t) => t.joinCode).toSet()),
      members: [
        TeamMember(
          userId: captainId,
          name: captainName,
          role: TeamRole.captain,
          primaryRole: PlayerRole.allRounder,
          phone: captainPhone,
        ),
      ],
    );
    _s.teams.add(team);
    return team;
  }

  @override
  Future<Team> updateTeam(Team team) async {
    await _s.wait();
    return _s.teams[_indexOf(team.id)] = team;
  }

  @override
  Future<Team> joinTeam(
    String code, {
    required String userId,
    required String name,
    required String phone,
  }) async {
    await _s.wait();
    final wanted = code.trim().toUpperCase();
    final i = _s.teams.indexWhere((t) => t.joinCode == wanted);
    if (i < 0) throw const RuleViolationException('No team uses that code.');
    final t = _s.teams[i];
    if (t.memberById(userId) != null) {
      throw RuleViolationException('You are already in ${t.name}.');
    }
    final member = TeamMember(
      userId: userId,
      name: name,
      role: TeamRole.player,
      primaryRole: PlayerRole.allRounder,
      phone: phone,
    );
    return _s.teams[i] = t.copyWith(members: [...t.members, member]);
  }

  @override
  Future<Team> addMember(
    String teamId, {
    required String name,
    required PlayerRole role,
    String phone = '',
    int? jersey,
  }) async {
    await _s.wait();
    final i = _indexOf(teamId);
    final t = _s.teams[i];
    if (phone.isNotEmpty && t.members.any((m) => m.phone == phone)) {
      throw const RuleViolationException('That number is already in the squad.');
    }
    final member = TeamMember(
      userId: _s.nextId('user'),
      name: name,
      role: TeamRole.player,
      primaryRole: role,
      phone: phone,
      jersey: jersey,
    );
    return _s.teams[i] = t.copyWith(members: [...t.members, member]);
  }

  @override
  Future<Team> removeMember(String teamId, String userId) async {
    await _s.wait();
    final i = _indexOf(teamId);
    final t = _s.teams[i];
    if (userId == t.captainId) {
      throw const RuleViolationException('The captain cannot be removed.');
    }
    final xi = _s.playingXis[teamId];
    if (xi != null) _s.playingXis[teamId] = xi.without(userId);
    for (final f in _s.fixtures.where((f) => f.teamId == teamId)) {
      _s.availability[f.id]?.remove(userId);
      final matchXi = _s.matchXis[f.id];
      if (matchXi != null) _s.matchXis[f.id] = matchXi.without(userId);
    }
    // Unpaid fees go with them; what they paid stays in the ledger.
    _s.dues.removeWhere(
        (d) => d.teamId == teamId && d.playerId == userId && !d.isPaid);
    return _s.teams[i] =
        t.copyWith(members: t.members.where((m) => m.userId != userId).toList());
  }

  int _indexOf(String teamId) {
    final i = _s.teams.indexWhere((t) => t.id == teamId);
    if (i < 0) throw const NotFoundException('Team');
    return i;
  }

  @override
  Future<List<TeamGround>> getGrounds(String teamId) async {
    await _s.wait(0.5);
    return _s.teamGrounds.where((g) => g.teamId == teamId).toList();
  }

  @override
  Future<void> addGround(TeamGround ground) async {
    await _s.wait();
    _s.teamGrounds.add(ground.copyWith(id: _s.nextId('ground')));
  }

  @override
  Future<void> removeGround(String groundId) async {
    await _s.wait(0.5);
    _s.teamGrounds.removeWhere((g) => g.id == groundId);
  }

  @override
  Future<PlayingXi> getPlayingXi(String teamId) async {
    await _s.wait(0.5);
    return _s.playingXis[teamId] ?? PlayingXi(teamId: teamId, entries: const []);
  }

  @override
  Future<PlayingXi?> getMatchXi(String fixtureId) async {
    await _s.wait(0.5);
    return _s.matchXis[fixtureId];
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
    final fixtureId = xi.fixtureId;
    if (fixtureId == null) {
      _s.playingXis[xi.teamId] = xi;
    } else {
      _s.matchXis[fixtureId] = xi;
    }
  }
}
