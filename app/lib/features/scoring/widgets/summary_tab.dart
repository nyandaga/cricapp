import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/match_scoring.dart';
import '../../../domain/scoring.dart';
import '../../../domain/stats.dart';
import 'match_data.dart';
import 'score_table.dart';

/// The match as it stands: score, rates, who is in, and this over.
class ScoreSummary extends StatelessWidget {
  const ScoreSummary({
    super.key,
    required this.scoring,
    required this.state,
    required this.homeName,
    required this.awayName,
    this.onBallTap,
  });

  /// Given by the scorer to make this over's balls editable.
  final ValueChanged<int>? onBallTap;

  final MatchScoring scoring;
  final MatchState state;
  final String homeName;
  final String awayName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = scoring;
    final s = state.current;
    final index = state.innings.length - 1;
    final names = playerNames(m);
    String team(bool home) => home ? homeName : awayName;
    final result = matchResult(
      m,
      state,
      homeName: homeName,
      awayName: awayName,
    );
    final chasing = index == 1;
    final need = state.target - s.total;
    final left = m.overs * 6 - s.legalBalls;
    final stand = s.partnership;
    final lastOut = s.fallOfWickets.lastOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: AppColors.header,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (chasing)
                    Text(
                      '${team(m.homeBats(0))} ${scoreText(state.innings[0])}',
                    ),
                  Text(team(m.homeBats(index))),
                  Text(
                    scoreText(s),
                    key: const Key('live-score'),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    [
                      '${m.overs} overs',
                      'CRR ${formatRatio(s.runRate)}',
                      if (!chasing && !s.complete && s.runRate != null)
                        'Projected ${(s.runRate! * m.overs).round()}',
                      if (chasing && !s.complete)
                        'RRR ${formatRatio(requiredRate(m, s, state.target))}',
                    ].join(' · '),
                  ),
                  if (result != null)
                    Text(
                      result.text,
                      key: const Key('result-text'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    )
                  else if (chasing)
                    Text(
                      'Need $need from $left balls',
                      key: const Key('need-text'),
                    )
                  else if (state.atBreak)
                    Text('Innings break. Target ${state.target}')
                  else
                    Text(
                      '${team(m.homeWonToss)} won the toss and chose to '
                      '${m.tossWinnerBats ? 'bat' : 'bowl'}',
                    ),
                ],
              ),
            ),
          ),
        ),
        if (!s.complete) ...[
          ScoreTable(
            columns: const ['Batter', 'R', 'B', '4s', '6s', 'SR'],
            rows: [
              for (final id in [s.strikerId, s.nonStrikerId].nonNulls)
                () {
                  final b = s.batters[id]!;
                  return [
                    '${names[id]}${id == s.strikerId ? ' *' : ''}',
                    '${b.runs}',
                    '${b.balls}',
                    '${b.fours}',
                    '${b.sixes}',
                    formatRatio(b.balls == 0 ? null : b.runs * 100 / b.balls),
                  ];
                }(),
            ],
          ),
          if (s.bowlerId != null)
            ScoreTable(
              columns: const ['Bowler', 'O', 'M', 'R', 'W', 'Econ'],
              rows: [
                () {
                  final b = s.bowlers[s.bowlerId];
                  return [
                    names[s.bowlerId]!,
                    formatOvers(b?.balls ?? 0),
                    '${b?.maidens ?? 0}',
                    '${b?.runs ?? 0}',
                    '${b?.wickets ?? 0}',
                    formatRatio(
                      (b?.balls ?? 0) == 0 ? null : b!.runs * 6 / b.balls,
                    ),
                  ];
                }(),
              ],
            ),
        ],
        const SizedBox(height: 8),
        if (onBallTap == null || s.thisOver.isEmpty)
          Text('This over: ${s.thisOver.isEmpty ? '–' : s.thisOver.join('  ')}',
              key: const Key('this-over'), style: theme.textTheme.titleSmall)
        else ...[
          Text('This over (tap a ball to change it)',
              style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 6,
            children: [
              for (var i = 0; i < s.thisOver.length; i++)
                ActionChip(
                  key: Key('over-ball-$i'),
                  label: Text(s.thisOver[i]),
                  onPressed: () => onBallTap!(i),
                ),
            ],
          ),
        ],
        if (stand != null) Text('Partnership: ${stand.runs} (${stand.balls})'),
        if (lastOut != null)
          Text(
            'Last wicket: ${names[lastOut.batterId]} '
            '${s.batters[lastOut.batterId]!.runs}, at ${lastOut.score}',
          ),
      ],
    );
  }
}
