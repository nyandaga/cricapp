import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:cricnation/data/fake/seed_data.dart';
import 'package:cricnation/data/local/data_storage.dart';
import 'package:cricnation/data/local/store_codec.dart';
import 'package:cricnation/data/models/match_performance.dart';
import 'package:cricnation/data/models/match_scoring.dart';
import 'package:cricnation/data/models/player_profile.dart';
import 'package:cricnation/data/models/preference.dart';
import 'package:cricnation/domain/scoring.dart';

void main() {
  DateTime clock() => DateTime(2026, 12, 21, 9);

  test('everything saved reads back the same', () {
    final s = SeedData.create(clock: clock);
    s.profiles['user-ravi'] =
        const PlayerProfile(userId: 'user-ravi', name: 'Ravi K', age: 27);
    s.preferences['user-ravi'] = const Preference(maxBudgetPaise: 500000);
    s.performances.add(const MatchPerformance(
        fixtureId: 'match-past', userId: 'user-ravi', batted: true, runs: 9));
    s.scorings['match-next'] = const MatchScoring(
      fixtureId: 'match-next',
      overs: 5,
      home: [ScorePlayer('a', 'A', leftHanded: true), ScorePlayer('b', 'B')],
      away: [ScorePlayer('x', 'X'), ScorePlayer('y', 'Y')],
      homeWonToss: true,
      tossWinnerBats: true,
      innings: [
        [
          SetStriker('a'),
          SetNonStriker('b'),
          SetBowler('x'),
          Delivery(runs: 4, area: FieldArea.point),
          SwapStrike(),
          Penalty(5),
          Delivery(
              kind: BallKind.wide,
              wicket: Wicket(WicketType.stumped, 'b', fielderId: 'y')),
          Retire('a', out: false),
          EndInnings(),
        ],
      ],
    );
    final data = encodeStore(s);

    final back = SeedData.create(clock: clock);
    restoreStore(back, data);
    expect(encodeStore(back), data);
    expect(back.profiles['user-ravi']!.name, 'Ravi K');
    final state = MatchState(back.scorings['match-next']!).current;
    expect(state.total, 10);
    expect(back.nextId('x'), s.nextId('x'));
  });

  test('unreadable data is refused', () {
    final s = SeedData.create(clock: clock);
    expect(() => restoreStore(s, '{"version": 99}'), throwsFormatException);
  });

  test('the file keeps the last save', () async {
    final dir = await Directory.systemTemp.createTemp('cricnation');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/data.json');
    final storage = await FileStorage.open(file);
    expect(storage.saved, isNull);
    storage.save('one');
    await storage.save('two');
    expect((await FileStorage.open(file)).saved, 'two');
    await storage.clear();
    expect(await file.exists(), isFalse);
  });
}
