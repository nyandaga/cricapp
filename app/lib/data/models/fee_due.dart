/// Money one player owes the team. Paid straight to the treasurer over UPI, so
/// "paid" is what a manager recorded, not a confirmed transaction.
class FeeDue {
  const FeeDue({
    required this.id,
    required this.teamId,
    required this.playerId,
    required this.playerName,
    required this.description,
    required this.amountPaise,
    this.fixtureId,
    this.paidOn,
  });

  final String id;
  final String teamId;
  final String playerId;

  /// Kept so the ledger still reads well after a player leaves.
  final String playerName;
  final String description;
  final int amountPaise;
  final String? fixtureId;
  final DateTime? paidOn;

  bool get isPaid => paidOn != null;

  FeeDue withPaidOn(DateTime? date) => FeeDue(
        id: id,
        teamId: teamId,
        playerId: playerId,
        playerName: playerName,
        description: description,
        amountPaise: amountPaise,
        fixtureId: fixtureId,
        paidOn: date,
      );
}
