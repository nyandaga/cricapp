import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'teams_profile_test.dart' show openTab, openTeamTab;

Future<void> openGladiators(WidgetTester tester) async {
  await openTab(tester, 'Teams');
  await tester.tap(find.text('Gachibowli Gladiators'));
  await tester.pumpAndSettle();
}

String counts(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('reply-counts'))).data!;

void main() {
  testWidgets('reply, nudge and post a poll', (tester) async {
    final opened = <Uri>[];
    await pumpApp(tester, opened: opened);
    await login(tester);
    await openGladiators(tester);
    expect(find.textContaining('9 in · 2 maybe · 2 yet to reply'),
        findsOneWidget);

    await tapKey(tester, 'match-match-next');
    expect(counts(tester), '9 available · 2 maybe · 1 out · 2 no reply');
    await tapKey(tester, 'post-poll');
    expect(opened.last.queryParameters['text'],
        contains('vs Jubilee Hills Warriors'));
    await tapKey(tester, 'rsvp-user-ravi-available');
    await tester.drag(find.byType(ListView).last, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(counts(tester), '10 available · 2 maybe · 1 out · 1 no reply');
    await tapKey(tester, 'nudge-u-vikram');
    expect(opened.last.path, startsWith('/9190000'));
  });

  testWidgets('pick a match XI from the default and send it', (tester) async {
    final opened = <Uri>[];
    await pumpApp(tester, opened: opened);
    await login(tester);
    await openGladiators(tester);
    await tapKey(tester, 'match-match-next');
    await tapKey(tester, 'pick-xi');
    // Mohammed Faisal is Out, so the draft has ten starters.
    expect(find.text('Starting XI (10/11)'), findsOneWidget);
    await tapKey(tester, 'bench-u-faisal-add');
    await tapKey(tester, 'save-xi');
    expect(find.text('Picked but marked Out: Mohammed Faisal'), findsOneWidget);
    await tapKey(tester, 'send-sheet');
    final text = opened.last.queryParameters['text']!;
    expect(text, contains('Ravi Kumar (C)'));
    expect(text, contains('11. Mohammed Faisal'));
  });

  testWidgets('add a match, change status and delete it', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openGladiators(tester);
    await openTeamTab(tester, 'Matches');
    await tapKey(tester, 'add-match');
    await tapKey(tester, 'match-save');
    expect(find.text('Enter the opponent'), findsOneWidget);
    await tester.enterText(
        find.byKey(const Key('match-opponent')), 'Uppal Titans');
    await tapKey(tester, 'match-venue');
    await tester.tap(find.text('Somewhere else').last);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('match-venue-name')), 'School ground');
    await tapKey(tester, 'match-save');
    expect(find.text('vs Uppal Titans'), findsOneWidget);
    await tapKey(tester, 'status-declined');
    await tapKey(tester, 'delete-match');
    await tapKey(tester, 'confirm-delete-match');
    expect(find.text('vs Uppal Titans'), findsNothing);
    expect(find.text('Upcoming'), findsOneWidget);
  });

  testWidgets('a confirmed booking becomes a match', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Bookings');
    await tester.tap(find.textContaining('Cricket').first);
    await tester.pumpAndSettle();
    await tapKey(tester, 'booking-match');
    await tester.enterText(
        find.byKey(const Key('match-opponent')), 'Uppal Titans');
    await tapKey(tester, 'match-save');
    // Let the team sheet's simulated load finish.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('vs Uppal Titans'), findsOneWidget);
  });

  testWidgets('a plain member can only set their own answer', (tester) async {
    await pumpApp(tester);
    await login(tester);
    await openTab(tester, 'Teams');
    await tester.tap(find.text('Kondapur Strikers'));
    await tester.pumpAndSettle();
    await openTeamTab(tester, 'Matches');
    expect(find.byKey(const Key('add-match')), findsNothing);
  });
}
