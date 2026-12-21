import 'package:cricnation/data/models/booking.dart';
import 'package:cricnation/data/models/pricing_rule.dart';
import 'package:cricnation/domain/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rules = [
    PricingRule(sessionTemplateId: 's1', dayType: DayType.weekday, pricePaise: 650000),
    PricingRule(sessionTemplateId: 's1', dayType: DayType.weekend, pricePaise: 850000),
  ];
  const addons = [
    BookingAddon(addonId: 'a1', name: 'Leather ball', qty: 2, unitPricePaise: 65000),
    BookingAddon(addonId: 'a2', name: 'Umpire', qty: 1, unitPricePaise: 150000),
  ];

  test('weekday vs weekend price', () {
    expect(sessionPriceFor(rules, 's1', DateTime(2026, 12, 23)), 650000); // Wed
    expect(sessionPriceFor(rules, 's1', DateTime(2026, 12, 26)), 850000); // Sat
    expect(sessionPriceFor(rules, 's1', DateTime(2026, 12, 27)), 850000); // Sun
  });

  test('public holiday on a weekday is priced as weekend', () {
    // 25 Dec 2026 is a Friday.
    expect(dayTypeFor(DateTime(2026, 12, 25)), DayType.weekend);
    expect(sessionPriceFor(rules, 's1', DateTime(2026, 12, 25)), 850000);
  });

  test('unknown session has no price', () {
    expect(sessionPriceFor(rules, 'nope', DateTime(2026, 12, 23)), isNull);
  });

  test('total = session + add-ons + platform fee', () {
    final p = priceBooking(
        sessionPaise: 650000, addons: addons, source: BookingSource.app);
    expect(p.addonsPaise, 280000); // 2 x 650 + 1500
    expect(p.feePaise, 4900);
    expect(p.totalPaise, 650000 + 280000 + 4900);
  });

  test('no add-ons', () {
    final p = priceBooking(
        sessionPaise: 650000, addons: const [], source: BookingSource.app);
    expect(p.totalPaise, 654900);
  });
}
