/// A ground the team saves for itself; not bookable through CricNation.
class TeamGround {
  const TeamGround({
    required this.id,
    required this.teamId,
    required this.name,
    required this.address,
    this.mapLink = '',
    this.notes = '',
  });

  final String id;
  final String teamId;
  final String name;
  final String address;

  /// Pasted web link, or empty.
  final String mapLink;
  final String notes;

  TeamGround copyWith({String? id}) => TeamGround(
        id: id ?? this.id,
        teamId: teamId,
        name: name,
        address: address,
        mapLink: mapLink,
        notes: notes,
      );
}
