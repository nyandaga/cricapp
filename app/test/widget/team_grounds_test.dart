import 'package:cricnation/domain/links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'team_matches_test.dart' show openGladiators;
import 'teams_profile_test.dart' show openTeamTab;

void main() {
  test('directions use a web link, else search for the place', () {
    expect(
        directionsUri(mapLink: 'https://maps.app.goo.gl/x', place: 'p')
            .toString(),
        'https://maps.app.goo.gl/x');
    final search = directionsUri(mapLink: 'javascript:1', place: 'Nets, ORR');
    expect(search.host, 'www.google.com');
    expect(search.queryParameters['query'], 'Nets, ORR');
  });

  testWidgets('save a ground, get directions, share, use it, remove it',
      (tester) async {
    final opened = <Uri>[];
    await pumpApp(tester, opened: opened);
    await login(tester);
    await openGladiators(tester);
    await tapKey(tester, 'team-grounds');

    await tapKey(tester, 'directions-tg-practice');
    expect(opened.last.queryParameters['query'],
        startsWith('ORR Practice Nets'));
    await tapKey(tester, 'share-location-tg-practice');
    expect(opened.last.host, 'wa.me');

    await tapKey(tester, 'add-ground');
    await tester.enterText(
        find.byKey(const Key('ground-name')), 'College Oval');
    await tester.enterText(find.byKey(const Key('ground-link')), 'nope');
    await tapKey(tester, 'ground-save');
    expect(find.text('Enter the address'), findsOneWidget);
    expect(find.text('Paste a link starting with https://'), findsOneWidget);
    await tester.enterText(
        find.byKey(const Key('ground-address')), 'Kondapur, Hyderabad');
    await tester.enterText(find.byKey(const Key('ground-link')), '');
    await tapKey(tester, 'ground-save');
    expect(find.text('College Oval'), findsOneWidget);

    // The saved ground is offered as a match venue.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openTeamTab(tester, 'Matches');
    await tapKey(tester, 'add-match');
    await tapKey(tester, 'match-venue');
    expect(find.text('College Oval'), findsWidgets);
    await tester.tap(find.text('College Oval').last);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openTeamTab(tester, 'Overview');
    await tapKey(tester, 'team-grounds');
    await tapKey(tester, 'remove-ground-tg-practice');
    await tapKey(tester, 'confirm-remove-ground');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('ORR Practice Nets'), findsNothing);
  });
}
