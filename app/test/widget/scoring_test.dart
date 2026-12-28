import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'team_matches_test.dart' show openGladiators;
import 'teams_profile_test.dart' show openTab;

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

/// The scorer reloads after each save; let that settle.
Future<void> ball(WidgetTester tester, String id) async {
  await tapKey(tester, 'ball-$id');
}

Future<void> skipArea(WidgetTester tester) => tapKey(tester, 'skip-area');

void main() {
  testWidgets('score a one-over match and see it in stats', (tester) async {
    final opened = <Uri>[];
    await pumpApp(tester, opened: opened);
    await login(tester);
    await openGladiators(tester);
    await tapKey(tester, 'match-match-next');
    await tapKey(tester, 'start-scoring');
    await tester.enterText(find.byKey(const Key('setup-overs')), '1');
    // Otherwise the focused field scrolls the button back out of the list.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapKey(tester, 'setup-start');

    await tapKey(tester, 'choose-striker');
    await tapKey(tester, 'pick-user-ravi');
    await tapKey(tester, 'choose-non-striker');
    await tapKey(tester, 'pick-u-arjun');
    await tapKey(tester, 'choose-bowler');
    await tapKey(tester, 'pick-opp-1');

    await ball(tester, '4');
    // Just right of the bowler is long off.
    final ground = tester.getRect(find.byKey(const Key('ground')));
    await tester.tapAt(ground.center + Offset(20, -ground.height * 0.4));
    await tester.pumpAndSettle();
    await ball(tester, 'wide');
    await tapKey(tester, 'runs-0');
    await ball(tester, '6');
    await skipArea(tester);
    expect(textOf(tester, 'live-score'), '11/0 (0.2)');

    // Correct the six to a two, then back.
    for (final (runs, score) in [('2', '7/0 (0.2)'), ('6', '11/0 (0.2)')]) {
      await tapKey(tester, 'over-ball-2');
      await tapKey(tester, 'fix-runs');
      await tapKey(tester, 'runs-$runs');
      await skipArea(tester);
      expect(textOf(tester, 'live-score'), score);
    }

    await ball(tester, 'wicket');
    await tapKey(tester, 'confirm-wicket');
    expect(textOf(tester, 'live-score'), '11/1 (0.3)');
    await tapKey(tester, 'undo');
    expect(textOf(tester, 'live-score'), '11/0 (0.2)');

    for (var i = 0; i < 4; i++) {
      await ball(tester, '0');
    }
    expect(textOf(tester, 'live-score'), '11/0 (1.0)');
    await tapKey(tester, 'second-innings');
    expect(textOf(tester, 'need-text'), 'Need 12 from 6 balls');

    await tapKey(tester, 'choose-striker');
    await tapKey(tester, 'pick-opp-1');
    await tapKey(tester, 'choose-non-striker');
    await tapKey(tester, 'pick-opp-2');
    await tapKey(tester, 'choose-bowler');
    await tapKey(tester, 'pick-user-ravi');
    await ball(tester, 'wicket');
    await tapKey(tester, 'confirm-wicket');
    await tapKey(tester, 'choose-striker');
    await tapKey(tester, 'pick-opp-3');
    for (var i = 0; i < 5; i++) {
      await ball(tester, '1');
      await skipArea(tester);
    }
    expect(
      textOf(tester, 'result-text'),
      'Gachibowli Gladiators won by 6 runs',
    );
    // Done opens the result, from where it can still be corrected.
    await tapKey(tester, 'scoring-done');
    expect(find.text('Correct score'), findsOneWidget);
    await tapKey(tester, 'continue-scoring');
    await tapKey(tester, 'undo');
    expect(find.byKey(const Key('result-text')), findsNothing);
    await ball(tester, '1');
    await skipArea(tester);
    expect(
      textOf(tester, 'result-text'),
      'Gachibowli Gladiators won by 6 runs',
    );
    await tapKey(tester, 'scoring-done');

    await tapKey(tester, 'tab-scorecard');
    expect(find.text('b Ravi Kumar'), findsOneWidget);
    await tapKey(tester, 'tab-commentary');
    expect(find.textContaining('OUT!'), findsOneWidget);
    await tester.scrollUntilVisible(
        find.textContaining('through long off to the boundary'), 200,
        scrollable: find
            .byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down)
            .hitTestable()
            .last);
    await tapKey(tester, 'share-score');
    expect(opened.last.queryParameters['text'], contains('won by 6 runs'));

    await openTab(tester, 'Home');
    expect(find.byKey(const Key('upcoming-match-next')), findsNothing);
    await tapKey(tester, 'tab-stats');
    expect(textOf(tester, 'stat-Runs'), '10');
    expect(textOf(tester, 'stat-Wickets'), '1');
    expect(textOf(tester, 'stat-Matches won'), '1');
  });
}
