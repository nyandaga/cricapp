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

/// [phone] is only used to open a WhatsApp chat for the captain or
/// vice-captain. It must never be displayed.
class TeamMember {
  const TeamMember({
    required this.userId,
    required this.name,
    required this.role,
    required this.primaryRole,
    this.battingStyle = 'Right-hand bat',
    this.bowlingStyle = '',
    this.phone = '',
    this.jersey,
  });

  final String userId;
  final String name;
  final TeamRole role;
  final PlayerRole primaryRole;
  final String battingStyle;
  final String bowlingStyle;

  /// 10-digit mobile number, or empty.
  final String phone;
  final int? jersey;
}
