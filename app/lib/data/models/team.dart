import 'team_member.dart';

class Team {
  const Team({
    required this.id,
    required this.name,
    required this.captainId,
    required this.members,
    this.homeArea = '',
  });

  final String id;
  final String name;
  final String captainId;
  final String homeArea;
  final List<TeamMember> members;

  Team copyWith({String? name, List<TeamMember>? members}) => Team(
        id: id,
        name: name ?? this.name,
        captainId: captainId,
        homeArea: homeArea,
        members: members ?? this.members,
      );

  TeamMember? memberById(String userId) {
    for (final m in members) {
      if (m.userId == userId) return m;
    }
    return null;
  }

  @override
  bool operator ==(Object other) => other is Team && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
