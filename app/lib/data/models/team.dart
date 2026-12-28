import 'team_member.dart';

class Team {
  const Team({
    required this.id,
    required this.name,
    required this.captainId,
    required this.members,
    required this.joinCode,
    this.homeArea = '',
    this.shortName = '',
    this.upiId = '',
    this.upiPayeeName = '',
  });

  final String id;
  final String name;
  final String captainId;
  final String homeArea;
  final List<TeamMember> members;

  /// Six characters players type to join.
  final String joinCode;
  final String shortName;

  /// Treasurer's UPI ID; match fees are paid straight to it.
  final String upiId;
  final String upiPayeeName;

  Team copyWith({
    String? name,
    List<TeamMember>? members,
    String? homeArea,
    String? shortName,
    String? upiId,
    String? upiPayeeName,
  }) =>
      Team(
        id: id,
        name: name ?? this.name,
        captainId: captainId,
        joinCode: joinCode,
        homeArea: homeArea ?? this.homeArea,
        members: members ?? this.members,
        shortName: shortName ?? this.shortName,
        upiId: upiId ?? this.upiId,
        upiPayeeName: upiPayeeName ?? this.upiPayeeName,
      );

  TeamMember? memberById(String userId) {
    for (final m in members) {
      if (m.userId == userId) return m;
    }
    return null;
  }

  /// Captain or vice-captain.
  bool canManage(String? userId) {
    final m = memberById(userId ?? '');
    return m != null && m.role != TeamRole.player;
  }

  @override
  bool operator ==(Object other) => other is Team && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
