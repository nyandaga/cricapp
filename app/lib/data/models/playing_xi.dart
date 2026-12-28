class PlayingXiEntry {
  const PlayingXiEntry({
    required this.userId,
    required this.battingOrder,
    this.isCaptain = false,
    this.isKeeper = false,
    this.isSubstitute = false,
  });

  final String userId;

  /// 1-based batting position. Substitutes continue after the starters.
  final int battingOrder;
  final bool isCaptain;
  final bool isKeeper;
  final bool isSubstitute;

  PlayingXiEntry copyWith({
    int? battingOrder,
    bool? isCaptain,
    bool? isKeeper,
    bool? isSubstitute,
  }) =>
      PlayingXiEntry(
        userId: userId,
        battingOrder: battingOrder ?? this.battingOrder,
        isCaptain: isCaptain ?? this.isCaptain,
        isKeeper: isKeeper ?? this.isKeeper,
        isSubstitute: isSubstitute ?? this.isSubstitute,
      );
}

class PlayingXi {
  const PlayingXi(
      {required this.teamId, required this.entries, this.fixtureId});

  final String teamId;

  /// Null for the team's default XI.
  final String? fixtureId;
  final List<PlayingXiEntry> entries;

  /// Copy without one player; the batting order is renumbered.
  PlayingXi without(String userId) {
    final rest = [...starters, ...substitutes].where((e) => e.userId != userId);
    var order = 0;
    return PlayingXi(
      teamId: teamId,
      fixtureId: fixtureId,
      entries: [for (final e in rest) e.copyWith(battingOrder: ++order)],
    );
  }

  List<PlayingXiEntry> get starters =>
      (entries.where((e) => !e.isSubstitute).toList()
        ..sort((a, b) => a.battingOrder.compareTo(b.battingOrder)));

  List<PlayingXiEntry> get substitutes =>
      (entries.where((e) => e.isSubstitute).toList()
        ..sort((a, b) => a.battingOrder.compareTo(b.battingOrder)));
}
