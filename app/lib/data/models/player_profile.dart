import 'team_member.dart';

const battingStyles = ['Right-hand bat', 'Left-hand bat'];

/// The empty string means the player does not bowl.
const bowlingStyles = [
  '',
  'Right-arm fast',
  'Right-arm medium',
  'Left-arm fast',
  'Left-arm medium',
  'Off-spin',
  'Leg-spin',
  'Left-arm orthodox',
];

/// What a player tells us about themselves.
class PlayerProfile {
  const PlayerProfile({
    required this.userId,
    this.name = '',
    this.age,
    this.role = PlayerRole.allRounder,
    this.battingStyle = 'Right-hand bat',
    this.bowlingStyle = '',
    this.photoPath,
    this.primaryTeamId,
  });

  final String userId;
  final String name;
  final int? age;
  final PlayerRole role;
  final String battingStyle;
  final String bowlingStyle;

  /// Image file on this phone.
  final String? photoPath;
  final String? primaryTeamId;

  bool get needsPhotoOrTeam => photoPath == null || primaryTeamId == null;
}
