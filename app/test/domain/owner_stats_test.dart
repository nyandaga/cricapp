import 'package:cricnation/data/models/booking.dart';
import 'package:cricnation/domain/owner_stats.dart';
import 'package:flutter_test/flutter_test.dart';

import '_fixtures.dart';

void main() {
  // Monday 21 Dec 2026.
  final monday = DateTime(2026, 12, 21);

  test('weekStartOf returns the Monday', () {
    expect(weekStartOf(DateTime(2026, 12, 27)), monday); // Sunday
    expect(weekStartOf(monday), monday);
  });

  test('atomic sessions exclude Full day', () {
    final atoms = atomicTemplates(allTemplates).map((t) => t.name).toList();
    expect(atoms, containsAll(['Morning', 'Afternoon', 'Evening']));
    expect(atoms, isNot(contains('Full day')));
  });

  test('empty week is 0% of 21 slots', () {
    final o = weeklyOccupancy(
        templates: allTemplates, bookings: const [], blocks: const [], weekStart: monday);
    expect(o.capacity, 21);
    expect(o.occupied, 0);
    expect(o.percent, 0);
  });

  test('a Full day booking fills Morning and Afternoon', () {
    final o = weeklyOccupancy(
      templates: allTemplates,
      bookings: [bookingFor(fullDay, DateTime(2026, 12, 22))],
      blocks: const [],
      weekStart: monday,
    );
    expect(o.occupied, 2);
    expect(o.percent, 10); // 2 / 21
  });

  test('cancelled bookings do not count; blocked sessions leave capacity', () {
    final o = weeklyOccupancy(
      templates: allTemplates,
      bookings: [
        bookingFor(morning, DateTime(2026, 12, 22), status: BookingStatus.cancelled),
        bookingFor(afternoon, DateTime(2026, 12, 23), id: 'b2'),
      ],
      blocks: [blockFor(DateTime(2026, 12, 24), t: morning)],
      weekStart: monday,
    );
    expect(o.capacity, 20);
    expect(o.occupied, 1);
  });

  test('maskPhone keeps first two and last two digits', () {
    expect(maskPhone('9876543210'), '98••••••10');
  });
}
