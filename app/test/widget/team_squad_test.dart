import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'teams_profile_test.dart' show openTab, openTeamTab;

void main() {
  testWidgets('join a team with a code; a bad code is rejected', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Teams');
    await tapKey(tester, 'join-team');
    await tester.enterText(find.byKey(const Key('join-code')), 'ZZZZZZ');
    await tapKey(tester, 'join-submit');
    expect(find.text('No team uses that code.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('join-code')), 'miya24');
    await tapKey(tester, 'join-submit');
    await openTeamTab(tester, 'Squad');
    expect(find.text('Members (3)'), findsOneWidget);
    // A plain player cannot manage the squad.
    expect(find.byKey(const Key('invite-player')), findsNothing);
    expect(find.byKey(const Key('edit-team')), findsNothing);
  });

  testWidgets('share code, message a player, filter and remove', (tester) async {
    final opened = <Uri>[];
    await pumpApp(tester, opened: opened);
    await login(tester);
    await openTab(tester, 'Teams');
    await tester.tap(find.text('Gachibowli Gladiators'));
    await tester.pumpAndSettle();

    await tapKey(tester, 'share-code');
    expect(opened.last.host, 'wa.me');
    expect(opened.last.queryParameters['text'], contains('GLAD24'));

    await openTeamTab(tester, 'Squad');
    await tapKey(tester, 'role-filter-keeper');
    expect(find.text('Karthik Sharma'), findsOneWidget);
    expect(find.text('Arjun Reddy'), findsNothing);
    await tapKey(tester, 'role-filter-all');

    await tapKey(tester, 'whatsapp-u-arjun');
    expect(opened.last.path, startsWith('/9190000'));
    // Numbers are used for the link but never shown.
    expect(find.textContaining('90000'), findsNothing);

    await tapKey(tester, 'member-menu-u-arjun');
    await tester.tap(find.text('Remove from team'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'confirm-remove');
    expect(find.text('Arjun Reddy removed'), findsOneWidget);
    expect(find.text('Arjun Reddy'), findsNothing);
    await tester.drag(find.byType(ListView).last, const Offset(0, 800));
    await tester.pumpAndSettle();
    expect(find.text('Members (13)'), findsOneWidget);
  });

  testWidgets('edit team rejects a bad UPI ID and saves a good one',
      (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Teams');
    await tester.tap(find.text('Gachibowli Gladiators'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'edit-team');
    await tester.enterText(find.byKey(const Key('team-upi')), 'nonsense');
    await tapKey(tester, 'create-team-submit');
    expect(find.textContaining('does not look like a UPI ID'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('team-upi')), 'gg@demo');
    await tester.enterText(find.byKey(const Key('team-short-name')), 'glad');
    await tapKey(tester, 'create-team-submit');
    expect(find.textContaining('GLAD ·'), findsOneWidget);
  });
}
