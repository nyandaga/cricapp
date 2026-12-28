import 'package:cricnation/data/models/fixture.dart';
import 'package:cricnation/data/models/playing_xi.dart';
import 'package:cricnation/domain/team_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('draft XI drops players marked out and renumbers', () {
    const base = PlayingXi(teamId: 't', entries: [
      PlayingXiEntry(userId: 'a', battingOrder: 1),
      PlayingXiEntry(userId: 'b', battingOrder: 2, isCaptain: true),
      PlayingXiEntry(userId: 'c', battingOrder: 3, isSubstitute: true),
    ]);
    final draft = draftMatchXi(base, 'm', {'a': Rsvp.out, 'b': Rsvp.maybe});
    expect(draft.fixtureId, 'm');
    expect(draft.entries.map((e) => (e.userId, e.battingOrder)),
        [('b', 1), ('c', 2)]);
    expect(draft.substitutes.single.userId, 'c');
    expect(base.entries, hasLength(3));
  });
}
