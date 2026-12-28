import 'package:flutter_test/flutter_test.dart';

import 'package:cricnation/data/models/fixture.dart';
import 'package:cricnation/data/models/match_scoring.dart';
import 'package:cricnation/domain/scoring.dart';

MatchScoring _match({int overs = 2, List<List<ScoreEvent>>? innings}) =>
    MatchScoring(
      fixtureId: 'f',
      overs: overs,
      home: const [
        ScorePlayer('a', 'A'),
        ScorePlayer('b', 'B'),
        ScorePlayer('c', 'C'),
      ],
      away: const [
        ScorePlayer('x', 'X'),
        ScorePlayer('y', 'Y'),
        ScorePlayer('z', 'Z'),
      ],
      homeWonToss: true,
      tossWinnerBats: true,
      innings: innings ?? const [[]],
    );

const _start = <ScoreEvent>[
  SetStriker('a'),
  SetNonStriker('b'),
  SetBowler('x'),
];

InningsState _play(List<ScoreEvent> events, {int overs = 2}) => replayInnings(
  _match(
    overs: overs,
    innings: [
      [..._start, ...events],
    ],
  ),
  0,
);

void main() {
  test('runs rotate strike and the over ends', () {
    final s = _play(const [
      Delivery(runs: 1),
      Delivery(runs: 4),
      Delivery(),
      Delivery(),
      Delivery(),
      Delivery(),
    ]);
    expect(s.total, 5);
    expect(s.legalBalls, 6);
    expect(s.batters['a']!.runs, 1);
    expect(s.batters['b']!.fours, 1);
    // B faced the last ball, then ends changed.
    expect(s.strikerId, 'a');
    expect(s.bowlerId, isNull);
    expect(s.previousBowlerId, 'x');
    expect(s.commentary.last.text, 'End of over 1: 5 runs, 5/0');
  });

  test('wides, no balls, byes and who is charged', () {
    final s = _play(const [
      Delivery(kind: BallKind.wide, runs: 1),
      Delivery(kind: BallKind.noBall, runs: 4),
      Delivery(runs: 2, runKind: RunKind.bye),
      Delivery(runs: 1, runKind: RunKind.legBye),
    ]);
    expect(s.total, 10);
    expect((s.wides, s.noBalls, s.byes, s.legByes), (2, 1, 2, 1));
    expect(s.legalBalls, 2);
    expect(s.bowlers['x']!.runs, 7);
    expect(s.batters['b']!.runs, 4);
    expect(s.batters['b']!.balls, 3);
    expect(s.freeHit, isFalse);
  });

  test('a maiden is counted', () {
    final s = _play(List.filled(6, const Delivery()));
    expect(s.bowlers['x']!.maidens, 1);
  });

  test('free hit lasts through a wide and limits wickets', () {
    final s = _play(const [
      Delivery(kind: BallKind.noBall),
      Delivery(kind: BallKind.wide),
    ]);
    expect(s.freeHit, isTrue);
    expect(
      wicketsAllowed(BallKind.fair, freeHit: true),
      isNot(contains(WicketType.bowled)),
    );
    expect(
      wicketsAllowed(BallKind.wide, freeHit: false),
      contains(WicketType.stumped),
    );
  });

  test('catch, run out and all out', () {
    final s = _play(const [
      Delivery(wicket: Wicket(WicketType.caught, 'a', fielderId: 'y')),
      SetStriker('c'),
      Delivery(runs: 1, wicket: Wicket(WicketType.runOut, 'b', fielderId: 'z')),
    ]);
    expect(s.total, 1);
    expect(s.wickets, 2);
    expect(s.complete, isTrue);
    expect(s.batters['a']!.dismissal, 'c Y b X');
    expect(s.batters['b']!.dismissal, 'run out (Z)');
    expect(s.bowlers['x']!.wickets, 1);
    expect(s.catches['y'], 1);
    expect(s.runOuts['z'], 1);
    expect(s.fallOfWickets.map((f) => f.score), [0, 1]);
  });

  test('retired hurt is not a wicket', () {
    final s = _play(const [Retire('a', out: false)]);
    expect(s.wickets, 0);
    expect(s.strikerId, isNull);
  });

  test('chase, result and figures', () {
    final m = _match(
      overs: 1,
      innings: [
        [..._start, const Delivery(runs: 4), const EndInnings()],
        const [
          SetStriker('x'),
          SetNonStriker('y'),
          SetBowler('a'),
          Delivery(runs: 6),
        ],
      ],
    );
    final state = MatchState(m);
    expect(state.finished, isTrue);
    final r = matchResult(m, state, homeName: 'Us', awayName: 'Them')!;
    expect(r.result, MatchResult.lost);
    expect(r.text, 'Them won by 2 wickets');
    final a = performancesFrom(m, state).first;
    expect((a.runs, a.notOut, a.ballsBowled, a.runsConceded), (4, true, 1, 6));
  });

  test('undo takes back the ball and the choices after it', () {
    final m = _match(
      innings: [
        [
          ..._start,
          const Delivery(wicket: Wicket(WicketType.bowled, 'a')),
          const SetStriker('c'),
        ],
      ],
    );
    final s = MatchState(undoLast(m)).current;
    expect(s.wickets, 0);
    expect(s.strikerId, 'a');
  });

  test('change and remove a ball in the over', () {
    final m = _match(innings: [
      [..._start, const Delivery(runs: 1), const Delivery(runs: 4)]
    ]);
    final edited = MatchState(editBall(m, 3, const Delivery(runs: 2))!).current;
    expect(edited.total, 6);
    // With two runs instead of one, A kept the strike and hit the four.
    expect(edited.batters['a']!.runs, 6);
    expect(edited.batters['b']!.runs, 0);
    expect(MatchState(editBall(m, 3, null)!).current.total, 4);
  });

  test('removing a wicket ignores the batter who came in', () {
    final m = _match(innings: [
      [
        ..._start,
        const Delivery(wicket: Wicket(WicketType.bowled, 'a')),
        const SetStriker('c'),
        const Delivery(runs: 4),
      ]
    ]);
    final s = MatchState(editBall(m, 3, const Delivery())!).current;
    expect(s.wickets, 0);
    expect(s.strikerId, 'a');
    expect(s.batters.containsKey('c'), isFalse);
  });

  test('a wicket added to a ball needs a replacement', () {
    final m = _match(innings: [
      [..._start, const Delivery(), const Delivery(runs: 4)]
    ]);
    const out = Delivery(wicket: Wicket(WicketType.bowled, 'a'));
    expect(editBall(m, 3, out), isNull);
    final s = MatchState(editBall(m, 3, out, newBatter: 'c')!).current;
    expect((s.wickets, s.batters['c']!.runs), (1, 4));
  });

  test('a finished over can be edited until the next bowler', () {
    final s = _play(List.filled(6, const Delivery()));
    expect(s.thisOver, hasLength(6));
    expect(_play([...List.filled(6, const Delivery()), const SetBowler('y')])
        .thisOver, isEmpty);
  });

  test('where the ball went is in the commentary', () {
    final s = _play(const [Delivery(runs: 4, area: FieldArea.cover)]);
    expect(s.commentary.single.text,
        'X to A, FOUR, through cover to the boundary');
  });

  test('a change cannot leave balls after the winning run', () {
    final m = _match(innings: [
      [..._start, const Delivery(runs: 1), const EndInnings()],
      [..._start, const Delivery(), const Delivery(runs: 2)],
    ]);
    expect(MatchState(m).finished, isTrue);
    expect(editBall(m, 3, const Delivery(runs: 4)), isNull);
    expect(editBall(m, 3, const Delivery(runs: 1)), isNotNull);
  });
}
