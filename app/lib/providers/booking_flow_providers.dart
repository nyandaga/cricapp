import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/blocked_session.dart';
import '../data/models/booking.dart';
import '../data/models/ground.dart';
import '../data/models/ground_addon.dart';
import '../data/models/pricing_rule.dart';
import '../data/models/session_template.dart';
import '../domain/availability.dart';
import '../domain/pricing.dart';
import 'data_providers.dart';

/// Everything needed to show availability and prices for one ground.
class GroundSchedule {
  const GroundSchedule({
    required this.ground,
    required this.templates,
    required this.rules,
    required this.addons,
    required this.bookings,
    required this.blocks,
  });

  final Ground ground;
  final List<SessionTemplate> templates;
  final List<PricingRule> rules;
  final List<GroundAddon> addons;
  final List<Booking> bookings;
  final List<BlockedSession> blocks;

  SlotAvailability slot(SessionTemplate t, DateTime date, DateTime now) =>
      checkSlot(
        template: t,
        date: date,
        now: now,
        groundTemplates: templates,
        bookings: bookings,
        blocks: blocks,
      );

  int priceFor(SessionTemplate t, DateTime date) =>
      sessionPriceFor(rules, t.id, date) ?? 0;

  SessionTemplate? templateById(String id) {
    for (final t in templates) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Templates sorted by start time (Full day after Morning).
  List<SessionTemplate> get sortedTemplates => [...templates]
    ..sort((a, b) {
      final c = a.startMinutes.compareTo(b.startMinutes);
      return c != 0 ? c : a.endMinutes.compareTo(b.endMinutes);
    });
}

final groundScheduleProvider =
    FutureProvider.family<GroundSchedule, String>((ref, groundId) async {
  final results = await (
    ref.watch(groundProvider(groundId).future),
    ref.watch(sessionTemplatesProvider(groundId).future),
    ref.watch(pricingRulesProvider(groundId).future),
    ref.watch(addonsProvider(groundId).future),
    ref.watch(groundBookingsProvider(groundId).future),
    ref.watch(blockedSessionsProvider(groundId).future),
  ).wait;
  return GroundSchedule(
    ground: results.$1,
    templates: results.$2,
    rules: results.$3,
    addons: results.$4,
    bookings: results.$5,
    blocks: results.$6,
  );
});
