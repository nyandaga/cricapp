import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'team_matches_test.dart' show openGladiators;
import 'teams_profile_test.dart' show openTeamTab;

Future<void> backToTop(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pay, remind, mark paid and undo', (tester) async {
    final opened = <Uri>[];
    await pumpApp(tester, opened: opened);
    await login(tester);
    await openGladiators(tester);
    await openTeamTab(tester, 'Fees');
    expect(find.text('₹3,200'), findsOneWidget);
    expect(find.text('₹1,200'), findsOneWidget);

    await tapKey(tester, 'pay-due-user-ravi');
    expect(opened.last.scheme, 'upi');
    expect(opened.last.queryParameters['pa'], 'gladiators@demo');
    await tapKey(tester, 'remind-due-u-pranav');
    expect(opened.last.queryParameters['text'], contains('₹400 is due'));

    await tapKey(tester, 'paid-due-u-pranav');
    await backToTop(tester);
    expect(find.text('₹3,600'), findsOneWidget);
    await tapKey(tester, 'fee-filter-paid');
    await tapKey(tester, 'undo-due-u-pranav');
    await backToTop(tester);
    expect(find.text('₹3,200'), findsOneWidget);
  });

  testWidgets('raise a match fee once for available players', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openGladiators(tester);
    await tapKey(tester, 'match-match-next');
    await tapKey(tester, 'collect-fee');
    await tapKey(tester, 'fee-submit');
    expect(find.text('Raised ₹400 for 9 players'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tapKey(tester, 'collect-fee');
    await tapKey(tester, 'fee-submit');
    expect(find.textContaining('No one to charge'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });

  testWidgets('without a UPI app the ID is copied instead', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    await pumpApp(tester, canOpen: false);
    await login(tester);
    await openGladiators(tester);
    await openTeamTab(tester, 'Fees');
    await tapKey(tester, 'pay-due-user-ravi');
    expect(find.text('No UPI app found. UPI ID copied.'), findsOneWidget);
    expect(copied, 'gladiators@demo');
  });
}
