import 'package:material_ui/material_ui.dart';

import '../../data/models/ground.dart';

IconData amenityIcon(Amenity a) => switch (a) {
      Amenity.floodlights => Icons.lightbulb_outline,
      Amenity.washroom => Icons.wc,
      Amenity.parking => Icons.local_parking,
      Amenity.pavilion => Icons.chair_alt_outlined,
      Amenity.scoreboard => Icons.scoreboard_outlined,
      Amenity.drinkingWater => Icons.water_drop_outlined,
      Amenity.firstAid => Icons.medical_services_outlined,
    };
