import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cricnation/providers/image_provider.dart';

import 'helpers.dart';
import 'team_matches_test.dart' show openGladiators;
import 'teams_profile_test.dart' show openTab, openTeamTab;

Future<void> fill(WidgetTester tester, String key, String text) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
}

String stat(WidgetTester tester, String label) =>
    tester.widget<Text>(find.byKey(Key('stat-$label'))).data!;

Color headerColour(WidgetTester tester) =>
    (tester.widget<Container>(find.byKey(const Key('player-header'))).decoration!
            as BoxDecoration)
        .color!;

void main() {
  testWidgets('landing page shows upcoming matches and empty stats',
      (tester) async {
    await pumpApp(tester);
    await login(tester);
    expect(find.byKey(const Key('upcoming-match-next')), findsOneWidget);
    expect(find.byKey(const Key('upcoming-match-past')), findsNothing);

    await tapKey(tester, 'tab-stats');
    expect(find.textContaining('No stats yet'), findsOneWidget);
    expect(stat(tester, 'Runs'), '0');
    expect(stat(tester, 'Batting average'), '–');

    await tapKey(tester, 'tab-records');
    expect(find.textContaining('No records yet'), findsOneWidget);
  });

  testWidgets('save details and primary team colours', (tester) async {
    await pumpApp(tester, overrides: [
      imagePickerProvider.overrideWithValue((_) async => '/tmp/me.jpg'),
    ]);
    await login(tester);
    await tapKey(tester, 'complete-profile');
    await tapKey(tester, 'profile-photo');
    await tapKey(tester, 'pick-gallery');
    await fill(tester, 'profile-name', 'Ravi K');
    await fill(tester, 'profile-age', '27');
    await tapKey(tester, 'profile-primary-team');
    await tester.tap(find.text('Kondapur Strikers').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'save-profile');

    // Saving returns to Home.
    expect(tester.widget<Text>(find.byKey(const Key('player-name'))).data,
        'Ravi K');
    expect(find.textContaining('27 years'), findsOneWidget);
    expect(headerColour(tester), const Color(0xFF253A6C));
    expect(find.byKey(const Key('complete-profile')), findsNothing);
  });

  testWidgets('figures entered on a match reach stats and records',
      (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openGladiators(tester);
    await openTeamTab(tester, 'Matches');
    await tapKey(tester, 'match-match-past');
    await tapKey(tester, 'result-won');
    await tapKey(tester, 'figures-user-ravi');
    await tapKey(tester, 'fig-batted');
    await fill(tester, 'fig-runs', '54');
    await fill(tester, 'fig-balls', '36');
    await fill(tester, 'fig-sixes', '10');
    await tapKey(tester, 'save-figures');
    expect(find.textContaining('add up to more than the runs'), findsOneWidget);
    await fill(tester, 'fig-sixes', '2');
    await fill(tester, 'fig-overs', '4');
    await fill(tester, 'fig-conceded', '21');
    await fill(tester, 'fig-wickets', '3');
    await tapKey(tester, 'save-figures');
    expect(find.textContaining('54 (36) · 3/21 (4.0)'), findsOneWidget);

    await openTab(tester, 'Home');
    await tapKey(tester, 'tab-stats');
    expect(stat(tester, 'Runs'), '54');
    expect(stat(tester, 'Matches won'), '1');
    expect(stat(tester, 'Best bowling'), '3/21');

    await tapKey(tester, 'tab-records');
    expect(stat(tester, 'Best figures'), startsWith('3/21 vs Manikonda Royals'));
    expect(stat(tester, 'Most runs'), 'Ravi Kumar, 54');
  });
}
