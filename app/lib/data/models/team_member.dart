enum TeamRole {
  captain('Captain'),
  vice('Vice-captain'),
  player('Player');

  const TeamRole(this.label);
  final String label;
}

enum PlayerRole {
  bat('Batter'),
  bowl('Bowler'),
  allRounder('All-rounder'),
  keeper('Wicket-keeper');

  const PlayerRole(this.label);
  final String label;
}

/// Phone numbers are intentionally not stored here: other players must never
/// see them.
class TeamMember {
  const TeamMember({
    required this.userId,
    required this.name,
    required this.role,
    required this.primaryRole,
    this.battingStyle = 'Right-hand bat',
    this.bowlingStyle = '',
  });

  final String userId;
  final String name;
  final TeamRole role;
  final PlayerRole primaryRole;
  final String battingStyle;
  final String bowlingStyle;
}
