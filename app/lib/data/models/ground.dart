enum PitchType {
  turf('Turf'),
  matting('Matting'),
  astro('Astro turf');

  const PitchType(this.label);
  final String label;
}

enum BallType {
  leather('Leather'),
  tennis('Tennis');

  const BallType(this.label);
  final String label;
}

enum GroundSize {
  full('Full size'),
  mini('Mini size');

  const GroundSize(this.label);
  final String label;
}

enum Amenity {
  floodlights('Floodlights'),
  washroom('Washroom'),
  parking('Parking'),
  pavilion('Pavilion'),
  scoreboard('Scoreboard'),
  drinkingWater('Drinking water'),
  firstAid('First aid');

  const Amenity(this.label);
  final String label;
}

class Ground {
  const Ground({
    required this.id,
    required this.name,
    required this.areaId,
    required this.address,
    required this.description,
    required this.pitchType,
    required this.ballTypesAllowed,
    required this.sizeCategory,
    required this.amenities,
    required this.rating,
    required this.ratingCount,
    required this.lat,
    required this.lng,
    required this.ownerId,
    required this.cancellationPolicy,
  });

  final String id;
  final String name;
  final String areaId;
  final String address;
  final String description;
  final PitchType pitchType;
  final Set<BallType> ballTypesAllowed;
  final GroundSize sizeCategory;
  final Set<Amenity> amenities;
  final double rating;
  final int ratingCount;
  final double lat;
  final double lng;
  final String ownerId;
  final String cancellationPolicy;

  bool get hasFloodlights => amenities.contains(Amenity.floodlights);

  Ground copyWith({
    String? name,
    String? description,
    Set<Amenity>? amenities,
    double? rating,
    int? ratingCount,
    String? cancellationPolicy,
  }) =>
      Ground(
        id: id,
        name: name ?? this.name,
        areaId: areaId,
        address: address,
        description: description ?? this.description,
        pitchType: pitchType,
        ballTypesAllowed: ballTypesAllowed,
        sizeCategory: sizeCategory,
        amenities: amenities ?? this.amenities,
        rating: rating ?? this.rating,
        ratingCount: ratingCount ?? this.ratingCount,
        lat: lat,
        lng: lng,
        ownerId: ownerId,
        cancellationPolicy: cancellationPolicy ?? this.cancellationPolicy,
      );

  @override
  bool operator ==(Object other) => other is Ground && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
