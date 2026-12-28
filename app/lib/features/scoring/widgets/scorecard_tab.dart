import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_header.dart';
import '../../../data/models/match_scoring.dart';
import '../../../domain/scoring.dart';
import '../../../domain/stats.dart';
import 'match_data.dart';
import 'score_table.dart';

/// Full batting and bowling cards, newest innings first.
class ScorecardTab extends StatelessWidget {
  const ScorecardTab({
    super.key,
    required this.scoring,
    required this.state,
    required this.homeName,
    required this.awayName,
  });

  final MatchScoring scoring;
  final MatchState state;
  final String homeName;
  final String awayName;

  @override
  Widget build(BuildContext context) {
    final names = playerNames(scoring);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
      children: [
        for (var i = state.innings.length - 1; i >= 0; i--)
          ..._innings(state.innings[i], i, names),
      ],
    );
  }

  List<Widget> _innings(InningsState s, int index, Map<String, String> names) {
    final home = scoring.homeBats(index);
    final squad = home ? scoring.home : scoring.away;
    final yetToBat = [
      for (final p in squad)
        if (!s.batters.containsKey(p.id)) p.name,
    ];
    return [
      SectionHeader('${home ? homeName : awayName}  ${scoreText(s)}'),
      ScoreTable(
        columns: const ['Batter', 'R', 'B', '4s', '6s', 'SR'],
        rows: [
          for (final b in s.batters.values)
            [
              names[b.id]!,
              '${b.runs}',
              '${b.balls}',
              '${b.fours}',
              '${b.sixes}',
              formatRatio(b.balls == 0 ? null : b.runs * 100 / b.balls),
            ],
        ],
        notes: [
          for (final b in s.batters.values)
            b.dismissal ?? (b.retiredHurt ? 'retired hurt' : 'not out'),
        ],
      ),
      Text(
        'Extras ${s.extras} (wd ${s.wides}, nb ${s.noBalls}, '
        'b ${s.byes}, lb ${s.legByes}, p ${s.penalties})',
      ),
      Text('Total ${scoreText(s)}, run rate ${formatRatio(s.runRate)}'),
      if (yetToBat.isNotEmpty)
        Text(
          '${s.complete ? 'Did not bat' : 'Yet to bat'}: '
          '${yetToBat.join(', ')}',
        ),
      ScoreTable(
        columns: const ['Bowler', 'O', 'M', 'R', 'W', 'Econ'],
        rows: [
          for (final b in s.bowlers.values)
            [
              names[b.id]!,
              formatOvers(b.balls),
              '${b.maidens}',
              '${b.runs}',
              '${b.wickets}',
              formatRatio(b.balls == 0 ? null : b.runs * 6 / b.balls),
            ],
        ],
      ),
      if (s.fallOfWickets.isNotEmpty)
        Text(
          'Fall of wickets: ${[for (final f in s.fallOfWickets) '${f.number}-${f.score} (${names[f.batterId]}, ${formatOvers(f.balls)})'].join(', ')}',
        ),
      if (s.partnerships.isNotEmpty)
        ScoreTable(
          columns: const ['Partnership', 'R', 'B'],
          rows: [
            for (final p in s.partnerships)
              [
                '${names[p.first]} & ${names[p.second]}',
                '${p.runs}',
                '${p.balls}',
              ],
          ],
        ),
    ];
  }
}
