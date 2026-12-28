import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets(
      'login -> grounds -> ground detail -> session -> add-ons -> checkout -> pay -> confirmation',
      (tester) async {
    await pumpApp(tester);
    await login(tester);
    expect(find.byKey(const Key('player-header')), findsOneWidget);

    // Grounds -> Greenfield (matches Ravi's saved preferences).
    await tapKey(tester, 'home-book-ground');
    await tester.tap(find.text('Greenfield Cricket Ground').last);
    await tester.pumpAndSettle();
    expect(find.text('Sessions and prices'), findsOneWidget);

    // Session: Sunday 27 Dec (6 days ahead), Morning.
    await tapKey(tester, 'book-a-session');
    await tapKey(tester, 'date-2026-12-27');
    await tester.tap(find.byKey(const Key('session-Morning')));
    await tester.pumpAndSettle();
    await tapKey(tester, 'session-continue');

    // Add-ons: two leather balls (₹650 each).
    expect(find.text('Add-ons'), findsWidgets);
    await tapKey(tester, 'addon-plus-g-greenfield-leather');
    await tapKey(tester, 'addon-plus-g-greenfield-leather');
    await tapKey(tester, 'addons-continue');

    // Checkout: Sunday morning ₹11,050 + ₹1,300 + ₹49 platform fee.
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Platform fee'), findsOneWidget);
    expect(find.text('₹49'), findsOneWidget);

    // First attempt fails (simulated), error banner appears.
    await tapKey(tester, 'checkout-pay');
    await tester.tap(find.byKey(const Key('simulate-failure')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay-now')));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('payment-error')), findsOneWidget);
    expect(find.text('Retry payment'), findsOneWidget);

    // Retry succeeds.
    await tapKey(tester, 'checkout-pay');
    await tester.tap(find.byKey(const Key('simulate-failure')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay-now')));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text("You're booked!"), findsOneWidget);
    expect(find.byKey(const Key('confirmed-booking-id')), findsOneWidget);
    expect(find.textContaining('CN-2612-'), findsOneWidget);
  });
}
