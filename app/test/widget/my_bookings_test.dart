import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
      of: find.byType(NavigationBar), matching: find.text(label)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('cancel shows refund preview first, then moves booking to Cancelled',
      (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Bookings');
    expect(find.text('Greenfield Cricket Ground'), findsOneWidget);

    await tester.tap(find.text('Greenfield Cricket Ground'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'cancel-booking');

    // Saturday 26 Dec 06:30 is more than 48 h away -> 100% of session + add-ons.
    expect(find.byKey(const Key('refund-preview')), findsOneWidget);
    expect(find.textContaining('100%'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsWidgets);
    expect(find.byKey(const Key('cancel-booking')), findsNothing);
  });

  testWidgets('completed booking can be reviewed once', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Bookings');
    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deccan Oval'));
    await tester.pumpAndSettle();

    await tapKey(tester, 'rate-ground');
    // Submitting without stars shows a validation message.
    await tapKey(tester, 'submit-review');
    expect(find.text('Please choose a star rating'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rating-star-4')));
    await tester.enterText(find.byKey(const Key('review-comment')), 'Smooth pitch');
    await tapKey(tester, 'submit-review');

    expect(find.text('Smooth pitch'), findsOneWidget);
    expect(find.byKey(const Key('rate-ground')), findsNothing);
  });
}
