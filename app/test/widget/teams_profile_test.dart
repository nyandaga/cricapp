import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
      of: find.byType(NavigationBar), matching: find.text(label)));
  await tester.pumpAndSettle();
}

Future<void> openTeamTab(WidgetTester tester, String label) async {
  await tester
      .tap(find.descendant(of: find.byType(TabBar), matching: find.text(label)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('teams: list, detail, XI validation and save', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Teams');
    expect(find.text('Gachibowli Gladiators'), findsOneWidget);
    expect(find.text('Kondapur Strikers'), findsOneWidget);

    await tester.tap(find.text('Gachibowli Gladiators'));
    await tester.pumpAndSettle();
    await openTeamTab(tester, 'Squad');
    expect(find.text('Members (14)'), findsOneWidget);
    expect(find.text('Invite player'), findsOneWidget);
    await openTeamTab(tester, 'Overview');

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Starting XI (11/11)'), findsOneWidget);
    expect(find.byKey(const Key('xi-errors')), findsNothing);

    // Dropping the captain from the XI -> inline validation, Save disabled.
    await tester.tap(find.byKey(const Key('captain-user-ravi')));
    await tester.pumpAndSettle();
    expect(find.text('• Choose one captain from the starters.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('save-xi'))).onPressed,
      isNull,
    );

    // Put the captain flag back and save.
    await tester.tap(find.byKey(const Key('captain-user-ravi')));
    await tester.pumpAndSettle();
    await tapKey(tester, 'save-xi');
    expect(find.text('Default playing XI'), findsOneWidget);
  });

  testWidgets('invite a player adds a member', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Teams');
    await tester.tap(find.text('Gachibowli Gladiators'));
    await tester.pumpAndSettle();
    await openTeamTab(tester, 'Squad');
    await tapKey(tester, 'invite-player');
    await tester.enterText(find.byKey(const Key('invite-name')), 'Teja Varma');
    await tester.enterText(find.byKey(const Key('invite-phone')), '9123456780');
    await tapKey(tester, 'invite-submit');
    expect(find.text('Invite sent to Teja Varma'), findsOneWidget);
    expect(find.text('Members (15)'), findsOneWidget);
  });

  testWidgets('create a team', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Teams');
    await tapKey(tester, 'create-team');
    await tester.enterText(find.byKey(const Key('team-name')), 'Hitech Hawks');
    await tapKey(tester, 'create-team-submit');
    expect(find.text('Hitech Hawks'), findsWidgets);
    await openTeamTab(tester, 'Squad');
    expect(find.text('Members (1)'), findsOneWidget);
  });

  testWidgets('profile: preferences, help, owner switch and logout', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Profile');
    expect(find.text('Ravi Kumar'), findsOneWidget);

    await tapKey(tester, 'profile-preferences');
    expect(find.text('Preferences'), findsWidgets);
    await tapKey(tester, 'save-preferences');
    expect(find.text('Profile'), findsWidgets);

    await tapKey(tester, 'profile-help');
    expect(find.text('Help & support'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapKey(tester, 'logout');
    expect(find.text('Continue'), findsOneWidget);
  });
}
