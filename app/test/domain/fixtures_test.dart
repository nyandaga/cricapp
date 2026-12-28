import 'package:cricnation/data/models/fixture.dart';
import 'package:cricnation/domain/fixtures.dart';
import 'package:cricnation/domain/links.dart';
import 'package:flutter_test/flutter_test.dart';

Fixture _f(String id, DateTime at,
        [FixtureStatus status = FixtureStatus.confirmed]) =>
    Fixture(
        id: id,
        teamId: 't',
        opponent: id,
        startAt: at,
        venueName: 'v',
        status: status);

void main() {
  final now = DateTime(2026, 12, 21, 9);

  test('upcoming includes today; next skips declined matches', () {
    final all = [
      _f('later', DateTime(2026, 12, 30)),
      _f('today', DateTime(2026, 12, 21, 7), FixtureStatus.declined),
      _f('soon', DateTime(2026, 12, 23)),
      _f('old', DateTime(2026, 12, 1)),
    ];
    expect(upcomingFixtures(all, now).map((f) => f.id),
        ['today', 'soon', 'later']);
    expect(pastFixtures(all, now).single.id, 'old');
    expect(nextFixture(all, now)!.id, 'soon');
  });

  test('reply counts ignore players no longer in the squad', () {
    final c = countReplies(
        ['a', 'b', 'c', 'd'],
        {'a': Rsvp.available, 'b': Rsvp.out, 'c': Rsvp.maybe, 'x': Rsvp.out});
    expect([c.available, c.maybe, c.out, c.noReply], [1, 1, 1, 1]);
  });

  test('WhatsApp links add the country code and encode text', () {
    final u = whatsAppUri('Hi & bye', phone: '90000 12345');
    expect(u.toString(), 'https://wa.me/919000012345?text=Hi%20%26%20bye');
    expect(whatsAppUri('x').path, '/');
  });
}
