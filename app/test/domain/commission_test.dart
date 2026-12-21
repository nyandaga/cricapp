import 'package:cricnation/data/models/booking.dart';
import 'package:cricnation/domain/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app booking: 6% of session + add-ons, platform fee excluded', () {
    final p = priceBooking(
        sessionPaise: 650000, addons: const [], source: BookingSource.app);
    expect(p.commissionPaise, 39000); // 6% of ₹6,500 = ₹390
    expect(p.ownerAmountPaise, 611000);
  });

  test('commission includes add-ons', () {
    const addons = [
      BookingAddon(addonId: 'a', name: 'Umpire', qty: 1, unitPricePaise: 150000),
    ];
    final p = priceBooking(
        sessionPaise: 650000, addons: addons, source: BookingSource.app);
    expect(p.commissionPaise, 48000); // 6% of ₹8,000
    expect(p.ownerAmountPaise, 800000 - 48000);
  });

  test('offline booking: no commission and no platform fee', () {
    final p = priceBooking(
        sessionPaise: 650000, addons: const [], source: BookingSource.ownerManual);
    expect(p.commissionPaise, 0);
    expect(p.feePaise, 0);
    expect(p.ownerAmountPaise, 650000);
    expect(p.totalPaise, 650000);
  });

  test('commission rounds to the nearest paisa', () {
    expect(commissionFor(1234, BookingSource.app), 74); // 74.04
    expect(commissionFor(1250, BookingSource.app), 75);
  });
}
