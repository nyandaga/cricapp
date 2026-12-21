import 'package:cricnation/data/fake/seed_data.dart';
import 'package:cricnation/data/models/booking.dart';
import 'package:cricnation/data/models/payout.dart';
import 'package:cricnation/data/repositories/exceptions.dart';
import 'package:cricnation/data/fake/fake_booking_repository.dart';
import 'package:cricnation/data/repositories/booking_repository.dart';
import 'package:cricnation/data/models/ground.dart';
import 'package:cricnation/domain/availability.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 21, 9);
  final store = SeedData.create(clock: () => now, latency: Duration.zero);

  test('seed shape matches the brief', () {
    expect(store.grounds, hasLength(8));
    expect(store.areas, hasLength(8));
    final ravi = store.bookings.where((b) => b.bookedByUserId == ravisId).toList();
    expect(ravi.where((b) => b.status == BookingStatus.confirmed), hasLength(1));
    expect(ravi.where((b) => b.status == BookingStatus.completed), hasLength(3));
    expect(ravi.where((b) => b.status == BookingStatus.cancelled), hasLength(1));
    expect(ravi.firstWhere((b) => b.status == BookingStatus.cancelled).refundPaise, greaterThan(0));
    expect(store.teams.firstWhere((t) => t.id == gladiatorsId).members, hasLength(14));
    expect(store.teams.firstWhere((t) => t.id == strikersId).members, hasLength(12));
    expect(store.payouts, hasLength(4));
    expect(store.payouts.where((p) => p.status == PayoutStatus.paid), hasLength(3));
    expect(store.blocks, hasLength(2));
    final gf = store.bookings.where((b) => b.groundId == greenfieldId).length;
    expect(gf, inInclusiveRange(22, 32));
  });

  test('no double bookings in seed data', () {
    for (final a in store.bookings.where((b) => b.blocksSession)) {
      for (final b in store.bookings.where((b) => b.blocksSession)) {
        if (a.id == b.id || a.groundId != b.groundId) continue;
        if (a.date != b.date) continue;
        expect(
          store.templateById(a.sessionTemplateId).overlaps(store.templateById(b.sessionTemplateId)),
          isFalse,
          reason: '${a.id} overlaps ${b.id}',
        );
      }
    }
  });

  test('a booking made via the repository blocks the slot and shows for owner', () async {
    final repo = FakeBookingRepository(store);
    final date = DateTime(2026, 12, 30); // Wednesday, free at Deccan Oval
    final created = await repo.createPendingBooking(NewBookingRequest(
      groundId: 'g-deccan',
      sessionTemplateId: 'g-deccan-morning',
      date: date,
      ballType: BallType.leather,
      addons: const [],
      teamId: gladiatorsId,
      teamName: 'Gachibowli Gladiators',
      userId: ravisId,
      contactPhone: '9876500001',
    ));
    expect(created.convenienceFeePaise, 4900);
    expect(
      () => repo.createPendingBooking(NewBookingRequest(
        groundId: 'g-deccan',
        sessionTemplateId: 'g-deccan-full',
        date: date,
        ballType: BallType.leather,
        addons: const [],
        teamId: gladiatorsId,
        teamName: 'x',
        userId: ravisId,
        contactPhone: '9876500001',
      )),
      throwsA(isA<SlotUnavailableException>()),
    );
    expect(
      () => repo.confirmPayment(created.id, method: PaymentMode.upi, simulateFailure: true),
      throwsA(isA<PaymentFailedException>()),
    );
    final confirmed = await repo.confirmPayment(created.id,
        method: PaymentMode.upi, simulateFailure: false);
    expect(confirmed.status, BookingStatus.confirmed);

    final slot = checkSlot(
      template: store.templateById('g-deccan-afternoon'),
      date: date,
      now: now,
      groundTemplates: store.templatesFor('g-deccan'),
      bookings: store.bookings,
      blocks: store.blocks,
    );
    expect(slot.status, SlotStatus.available);
  });

  test('blocking a session in owner mode hides it for players', () async {
    final repo = FakeBookingRepository(store);
    final date = DateTime(2026, 12, 31);
    await repo.blockSession(
        groundId: greenfieldId,
        date: date,
        reason: 'Test',
        sessionTemplateId: '$greenfieldId-morning');
    final slot = checkSlot(
      template: store.templateById('$greenfieldId-morning'),
      date: date,
      now: now,
      groundTemplates: store.templatesFor(greenfieldId),
      bookings: store.bookings,
      blocks: store.blocks,
    );
    expect(slot.status, SlotStatus.blocked);
  });
}
