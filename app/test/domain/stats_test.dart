import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:cricnation/data/models/fixture.dart';
import 'package:cricnation/data/models/match_performance.dart';
import 'package:cricnation/domain/colours.dart';
import 'package:cricnation/domain/stats.dart';

Fixture _match(String id, {String format = 'T20', int year = 2026}) => Fixture(
      id: id,
      teamId: 't',
      opponent: 'Royals',
      startAt: DateTime(year, 5, 1, 7),
      venueName: 'Oval',
      format: format,
    );

StatLine _line(MatchPerformance p, [Fixture? f]) =>
    StatLine(p, f ?? _match(p.fixtureId));

void main() {
  test('totals, averages and bests', () {
    final s = CareerStats([
      _line(const MatchPerformance(
          fixtureId: 'a', userId: 'u', batted: true, runs: 60, ballsFaced: 40,
          ballsBowled: 24, runsConceded: 30, wickets: 2)),
      _line(const MatchPerformance(
          fixtureId: 'b', userId: 'u', batted: true, runs: 60, ballsFaced: 50,
          notOut: true, ballsBowled: 22, runsConceded: 20, wickets: 2)),
      _line(const MatchPerformance(
          fixtureId: 'c', userId: 'u', batted: true, catches: 1)),
    ]);
    expect(s.matches, 3);
    expect(s.runs, 120);
    expect(s.battingAverage, 60); // two dismissals
    expect(formatRatio(s.battingStrikeRate), '133.33');
    expect(s.fifties, 2);
    expect(s.ducks, 1);
    expect(formatScore(s.highest!.performance), '60*');
    expect(formatBowling(s.bestBowling!.performance), '2/20');
    expect(s.bowlingAverage, 12.5);
    expect(formatOvers(s.ballsBowled), '7.4');
    expect(formatRatio(s.economy), '6.52');
  });

  test('nothing to divide by shows a dash', () {
    final s = CareerStats(const []);
    expect(formatRatio(s.battingAverage), '–');
    expect(formatRatio(s.economy), '–');
    expect(s.highest, isNull);
  });

  test('filter by format and year', () {
    final f = _match('a', format: 'ODI', year: 2025);
    expect(const StatFilter().matches(f), isTrue);
    expect(const StatFilter(format: 'T20').matches(f), isFalse);
    expect(const StatFilter(format: 'ODI', year: 2025).matches(f), isTrue);
    expect(const StatFilter(year: 2026).matches(f), isFalse);
  });

  test('overs are read as balls', () {
    expect(parseOvers(''), 0);
    expect(parseOvers('4'), 24);
    expect(parseOvers('3.4'), 22);
    expect(parseOvers('3.6'), isNull);
    expect(parseOvers('x'), isNull);
  });

  test('impossible figures are rejected', () {
    MatchPerformance p({int runs = 0, int sixes = 0, int wickets = 0}) =>
        MatchPerformance(
            fixtureId: 'a', userId: 'u', runs: runs, sixes: sixes,
            wickets: wickets);
    expect(performanceError(p(runs: 6, sixes: 1)), isNull);
    expect(performanceError(p(runs: 5, sixes: 1)), isNotNull);
    expect(performanceError(p(wickets: 1)), 'Enter the overs bowled.');
  });

  test('logo colour ignores white and transparent pixels', () {
    final pixels = Uint8List.fromList([
      for (var i = 0; i < 5; i++) ...[255, 255, 255, 255],
      for (var i = 0; i < 3; i++) ...[200, 16, 46, 255],
      0, 0, 255, 0,
    ]);
    expect(dominantColour(pixels), 0xFFC8102E);
    expect(dominantColour(Uint8List.fromList([0, 0, 0, 0])), isNull);
  });
}
