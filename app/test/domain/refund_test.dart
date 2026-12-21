import 'package:cricnation/domain/refund.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 12, 27, 6, 30);
  RefundResult at(Duration before) => refundForPlayerCancellation(
        sessionPaise: 650000,
        addonsPaise: 100000,
        startAt: start,
        now: start.subtract(before),
      );

  test('49 h before start: full refund of session + add-ons', () {
    final r = at(const Duration(hours: 49));
    expect(r.percent, 100);
    expect(r.refundPaise, 750000);
  });

  test('30 h before start: 50% refund', () {
    final r = at(const Duration(hours: 30));
    expect(r.percent, 50);
    expect(r.refundPaise, 375000);
  });

  test('5 h before start: no refund', () {
    final r = at(const Duration(hours: 5));
    expect(r.percent, 0);
    expect(r.refundPaise, 0);
  });

  test('boundaries: exactly 48 h is 50%, exactly 24 h is 50%, just under is 0', () {
    expect(at(const Duration(hours: 48)).percent, 50);
    expect(at(const Duration(hours: 24)).percent, 50);
    expect(at(const Duration(hours: 23, minutes: 59)).percent, 0);
  });
}
