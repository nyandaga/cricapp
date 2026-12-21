enum AddonKind {
  ball('Ball'),
  umpire('Umpire'),
  scorer('Scorer'),
  water('Water'),
  other('Other');

  const AddonKind(this.label);
  final String label;
}

class GroundAddon {
  const GroundAddon({
    required this.id,
    required this.groundId,
    required this.name,
    required this.kind,
    required this.pricePaise,
    required this.maxQty,
  });

  final String id;
  final String groundId;
  final String name;
  final AddonKind kind;
  final int pricePaise;
  final int maxQty;

  GroundAddon copyWith({int? pricePaise}) => GroundAddon(
        id: id,
        groundId: groundId,
        name: name,
        kind: kind,
        pricePaise: pricePaise ?? this.pricePaise,
        maxQty: maxQty,
      );
}
