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
    this.logoPath,
    this.colour = defaultColour,
    this.accent = defaultAccent,
  });

  static const defaultColour = 0xFF135C30;
  static const defaultAccent = 0xFFE1A035;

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

  /// Image file on this phone.
  final String? logoPath;

  /// Team colours as 0xAARRGGBB.
  final int colour;
  final int accent;

  Team copyWith({
    String? name,
    List<TeamMember>? members,
    String? homeArea,
    String? shortName,
    String? upiId,
    String? upiPayeeName,
    String? logoPath,
    int? colour,
    int? accent,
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
        logoPath: logoPath ?? this.logoPath,
        colour: colour ?? this.colour,
        accent: accent ?? this.accent,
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
