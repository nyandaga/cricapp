import 'package:cricnation/data/models/booking.dart';
import 'package:cricnation/data/models/pricing_rule.dart';
import 'package:cricnation/domain/availability.dart';
import 'package:flutter_test/flutter_test.dart';

import '_fixtures.dart';

void main() {
  // Monday 21 Dec 2026, 10:00. Target day: Wednesday 23 Dec (weekday).
  final now = DateTime(2026, 12, 21, 10);
  final day = DateTime(2026, 12, 23);

  SlotAvailability check(
    t, {
    List<Booking> bookings = const [],
    List blocks = const [],
    DateTime? date,
  }) =>
      checkSlot(
        template: t,
        date: date ?? day,
        now: now,
        groundTemplates: allTemplates,
        bookings: bookings,
        blocks: List.from(blocks.cast()),
      );

  test('free session is available', () {
    expect(check(morning).status, SlotStatus.available);
  });

  test('Full day booking blocks Morning and Afternoon', () {
    final b = [bookingFor(fullDay, day)];
    expect(check(morning, bookings: b).status, SlotStatus.booked);
    expect(check(afternoon, bookings: b).status, SlotStatus.booked);
    expect(check(fullDay, bookings: b).status, SlotStatus.booked);
  });

  test('Morning booking blocks Full day but not Afternoon or Evening', () {
    final b = [bookingFor(morning, day)];
    expect(check(fullDay, bookings: b).status, SlotStatus.booked);
    expect(check(afternoon, bookings: b).status, SlotStatus.available);
    expect(check(evening, bookings: b).status, SlotStatus.available);
  });

  test('Full day does not clash with back-to-back Evening', () {
    final b = [bookingFor(fullDay, day)];
    expect(check(evening, bookings: b).status, SlotStatus.available);
  });

  test('pending payment holds the slot, cancelled/expired do not', () {
    expect(
        check(morning,
                bookings: [bookingFor(morning, day, status: BookingStatus.pendingPayment)])
            .status,
        SlotStatus.booked);
    expect(
        check(morning,
                bookings: [bookingFor(morning, day, status: BookingStatus.cancelled)])
            .status,
        SlotStatus.available);
    expect(
        check(morning,
                bookings: [bookingFor(morning, day, status: BookingStatus.expired)])
            .status,
        SlotStatus.available);
  });

  test('a booking on another day does not matter', () {
    final b = [bookingFor(morning, DateTime(2026, 12, 24))];
    expect(check(morning, bookings: b).status, SlotStatus.available);
  });

  test('blocked single session makes overlapping sessions unavailable', () {
    final blocks = [blockFor(day, t: morning)];
    expect(check(morning, blocks: blocks).status, SlotStatus.blocked);
    expect(check(fullDay, blocks: blocks).status, SlotStatus.blocked);
    expect(check(afternoon, blocks: blocks).status, SlotStatus.available);
  });

  test('whole-day block makes every session unavailable', () {
    final blocks = [blockFor(day)];
    for (final t in allTemplates) {
      expect(check(t, blocks: blocks).status, SlotStatus.blocked);
    }
  });

  test('sessions that already started are past', () {
    expect(check(morning, date: DateTime(2026, 12, 21)).status, SlotStatus.past);
    expect(check(afternoon, date: DateTime(2026, 12, 21)).status, SlotStatus.available);
    expect(check(morning, date: DateTime(2026, 12, 20)).status, SlotStatus.past);
  });

  test('session not offered on that day type', () {
    final weekendOnly = tmpl('Weekend special', 390, 750, days: {DayType.weekend});
    final r = checkSlot(
      template: weekendOnly,
      date: day,
      now: now,
      groundTemplates: [weekendOnly],
      bookings: const [],
      blocks: const [],
    );
    expect(r.status, SlotStatus.notOffered);
  });

  test('booking window is 14 days starting today', () {
    expect(isWithinBookingWindow(DateTime(2026, 12, 21), now), isTrue);
    expect(isWithinBookingWindow(DateTime(2027, 1, 3), now), isTrue);
    expect(isWithinBookingWindow(DateTime(2027, 1, 4), now), isFalse);
    expect(isWithinBookingWindow(DateTime(2026, 12, 20), now), isFalse);
  });
}
