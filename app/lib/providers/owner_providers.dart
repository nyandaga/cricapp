import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'booking_flow_providers.dart';
import 'data_providers.dart';

/// Schedule (templates, prices, bookings, blocks, add-ons) of the owner's ground.
final ownerScheduleProvider = FutureProvider<GroundSchedule>((ref) async {
  final ground = await ref.watch(ownerGroundProvider.future);
  return ref.watch(groundScheduleProvider(ground.id).future);
});
