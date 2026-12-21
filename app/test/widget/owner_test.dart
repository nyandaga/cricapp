import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
      of: find.byType(NavigationBar), matching: find.text(label)));
  await tester.pumpAndSettle();
}

Future<void> pay(WidgetTester tester) async {
  await tapKey(tester, 'checkout-pay');
  await tester.tap(find.byKey(const Key('pay-now')));
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('owner login lands on the dashboard with seed data', (tester) async {
    await pumpApp(tester);
    await login(tester, phone: '9000000002');
    expect(find.text('Greenfield Cricket Ground'), findsWidgets);
    expect(find.text("Today's sessions"), findsOneWidget);
    expect(find.byKey(const Key('kpi-bookings')), findsOneWidget);
    expect(find.byKey(const Key('kpi-revenue')), findsOneWidget);
    expect(find.byKey(const Key('kpi-occupancy')), findsOneWidget);
  });

  testWidgets('a booking made as Ravi shows up in Owner mode', (tester) async {
    await pumpApp(tester);
    await login(tester);

    await tapKey(tester, 'home-book-ground');
    await tester.tap(find.text('Greenfield Cricket Ground').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'book-a-session');
    await tapKey(tester, 'date-2026-12-27');
    await tester.tap(find.byKey(const Key('session-Morning')));
    await tester.pumpAndSettle();
    await tapKey(tester, 'session-continue');
    await tapKey(tester, 'addons-skip');
    await pay(tester);
    expect(find.text("You're booked!"), findsOneWidget);
    await tapKey(tester, 'confirmed-done');

    await openTab(tester, 'Profile');
    await tapKey(tester, 'demo-switch-owner');
    expect(find.text("Today's sessions"), findsOneWidget);
    // The newest app booking is Ravi's Sunday morning one.
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('Gachibowli Gladiators booked Morning'), findsWidgets);
  });

  testWidgets('a session blocked by the owner is unavailable for players',
      (tester) async {
    await pumpApp(tester);
    await login(tester, phone: '9000000002');

    await openTab(tester, 'Calendar');
    await tapKey(tester, 'date-2026-12-27');
    await tester.tap(find.byKey(const Key('cal-Morning')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('slot-block')));
    await tester.pumpAndSettle();
    expect(find.text('Blocked'), findsWidgets);
    // Let the confirmation snackbar disappear so it cannot cover buttons.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    // Owner -> Player mode, then look at the same day in the picker.
    await openTab(tester, 'Ground');
    await tapKey(tester, 'switch-to-player');
    await openTab(tester, 'Grounds');
    await tester.tap(find.text('Greenfield Cricket Ground').hitTestable().first);
    await tester.pumpAndSettle();
    await tapKey(tester, 'book-a-session');
    await tapKey(tester, 'date-2026-12-27');
    expect(find.text('Unavailable'), findsWidgets);
    // Full day overlaps the blocked Morning, so it is unavailable too.
    expect(find.text('Afternoon'), findsOneWidget);
  });

  testWidgets('owner adds an offline booking, then cancels it', (tester) async {
    await pumpApp(tester);
    await login(tester, phone: '9000000002');

    await tapKey(tester, 'add-offline-booking');
    await tester.enterText(find.byKey(const Key('manual-team')), 'Walk-in XI');
    await tester.enterText(find.byKey(const Key('manual-phone')), '9123456789');
    await tapKey(tester, 'date-2026-12-27');
    await tapKey(tester, 'manual-session-Morning');
    await tapKey(tester, 'manual-save');

    expect(find.text('Walk-in XI'), findsOneWidget);
    expect(find.text('Offline'), findsWidgets);
    expect(find.text('+91 9123456789'), findsOneWidget); // confirmed: contact visible

    await tapKey(tester, 'owner-cancel-booking');
    expect(find.byKey(const Key('owner-refund-preview')), findsOneWidget);
    await tester.tap(find.byKey(const Key('owner-confirm-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsWidgets);
    expect(find.text('+91 91••••••89'), findsOneWidget); // masked once not confirmed
  });

  testWidgets('owner marks a started booking completed', (tester) async {
    await pumpApp(tester);
    await login(tester, phone: '9000000002');
    // Today's Morning (06:30) already started at 09:00: Madhapur Mavericks.
    await tester.tap(find.text('Madhapur Mavericks').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('owner-cancel-booking')), findsNothing);
    await tapKey(tester, 'mark-completed');
    expect(find.text('Completed'), findsWidgets);
    expect(find.byKey(const Key('mark-completed')), findsNothing);
  });

  testWidgets('owner edits a session price and sees payouts', (tester) async {
    await pumpApp(tester);
    await login(tester, phone: '9000000002');

    await openTab(tester, 'Ground');
    await tapKey(tester, 'price-Morning-weekday');
    await tester.enterText(find.byKey(const Key('amount-field')), '9000');
    await tester.tap(find.byKey(const Key('amount-save')));
    await tester.pumpAndSettle();
    expect(find.text('₹9,000'), findsWidgets);

    await openTab(tester, 'Payouts');
    expect(find.text('Paid'), findsNWidgets(3));
    expect(find.text('Pending'), findsOneWidget);
    await tester.tap(find.text('Pending'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bookings in this period'), findsOneWidget);
  });
}
