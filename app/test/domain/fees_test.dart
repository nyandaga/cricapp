import 'package:cricnation/data/fake/fake_fee_repository.dart';
import 'package:cricnation/data/fake/fake_team_repository.dart';
import 'package:cricnation/data/fake/seed_data.dart';
import 'package:cricnation/domain/fees.dart';
import 'package:cricnation/domain/links.dart';
import 'package:cricnation/domain/team_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 21, 9);

  test('totals, no double charge, and removal keeps paid dues', () async {
    final store = SeedData.create(clock: () => now, latency: Duration.zero);
    final fees = FakeFeeRepository(store);
    var totals = feeTotals(await fees.getDues(gladiatorsId));
    expect([totals.collectedPaise, totals.outstandingPaise, totals.dueCount],
        [320000, 120000, 3]);

    final players = {'u-arjun': 'Arjun Reddy', 'u-sai': 'Sai Teja'};
    final created = await fees.raise(
        teamId: gladiatorsId,
        players: players,
        description: 'Match fee',
        amountPaise: 40000,
        fixtureId: 'match-past');
    expect(created, 1); // Arjun was already charged for that match.

    final teams = FakeTeamRepository(store);
    await teams.removeMember(gladiatorsId, 'u-arjun'); // had paid
    await teams.removeMember(gladiatorsId, 'u-pranav'); // had not
    final dues = await fees.getDues(gladiatorsId);
    expect(dues.any((d) => d.playerId == 'u-arjun'), isTrue);
    expect(dues.any((d) => d.playerId == 'u-pranav'), isFalse);
  });

  test('UPI link carries payee, amount and note', () {
    final u = upiPayUri(
        upiId: 'gg@demo',
        payeeName: 'Ravi Kumar',
        amountPaise: 40000,
        note: 'Fee vs A & B',
        reference: 'due-1');
    expect(u.scheme, 'upi');
    expect(u.host, 'pay');
    expect(u.queryParameters, {
      'pa': 'gg@demo',
      'pn': 'Ravi Kumar',
      'am': '400.00',
      'cu': 'INR',
      'tn': 'Fee vs A & B',
      'tr': 'due-1',
    });
  });

  test('UPI shape and short names', () {
    expect(isValidUpiId('team.a@okaxis'), isTrue);
    expect(isValidUpiId('nonsense'), isFalse);
    expect(suggestShortName('Gachibowli Gladiators'), 'GG');
    expect(suggestShortName('Hawks'), 'HAW');
    expect(newJoinCode(const {}), matches(RegExp(r'^[A-Z2-9]{6}$')));
  });
}
