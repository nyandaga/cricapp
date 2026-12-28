import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/team.dart';
import '../../../domain/stats.dart';
import '../../../providers/data_providers.dart';
import 'stat_table.dart';

class PlayerStatsTab extends ConsumerStatefulWidget {
  const PlayerStatsTab({super.key, required this.teams});

  final List<Team> teams;

  @override
  ConsumerState<PlayerStatsTab> createState() => _State();
}

class _State extends ConsumerState<PlayerStatsTab> {
  String? _format;
  int? _year;
  String? _teamId;
  String? _opponent;
  String? _venue;

  Widget _filter<T extends Object>(String name, T? value, Iterable<T> options,
      ValueChanged<T?> onChanged,
      [String Function(T)? label]) {
    final list = options.toSet().toList();
    return FractionallySizedBox(
      widthFactor: 0.48,
      child: DropdownButtonFormField<T?>(
        key: Key('filter-$name'),
        initialValue: list.contains(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: name),
        items: [
          DropdownMenuItem<T?>(value: null, child: const Text('All')),
          for (final o in list)
            DropdownMenuItem<T?>(
              value: o,
              child: Text(label?.call(o) ?? '$o',
                  overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) => setState(() => onChanged(v)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AsyncValueView(
      value: ref.watch(myStatLinesProvider),
      onRetry: () => ref.invalidate(myStatLinesProvider),
      data: (lines) {
        final filter = StatFilter(
          format: _format,
          year: _year,
          teamId: _teamId,
          opponent: _opponent,
          venue: _venue,
        );
        final s = CareerStats(lines.where((l) => filter.matches(l.fixture)));
        final matches = lines.map((l) => l.fixture);
        String teamName(String id) {
          for (final t in widget.teams) {
            if (t.id == id) return t.name;
          }
          return 'Former team';
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (lines.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                    'No stats yet. After a match, add your figures from the '
                    "match page under your team's Matches tab."),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _filter('Format', _format, matches.map((f) => f.format),
                      (v) => _format = v),
                  _filter('Year', _year, matches.map((f) => f.startAt.year),
                      (v) => _year = v),
                  _filter('Team', _teamId, matches.map((f) => f.teamId),
                      (v) => _teamId = v, teamName),
                  _filter('Opponent', _opponent, matches.map((f) => f.opponent),
                      (v) => _opponent = v),
                  _filter('Ground', _venue, matches.map((f) => f.venueName),
                      (v) => _venue = v),
                ],
              ),
            const SectionHeader('Batting'),
            StatTable(rows: [
              ('Matches', '${s.matches}'),
              ('Matches won', '${s.won}'),
              ('Innings', '${s.innings}'),
              ('Not outs', '${s.notOuts}'),
              ('Runs', '${s.runs}'),
              (
                'Highest score',
                s.highest == null ? '–' : formatScore(s.highest!.performance)
              ),
              ('Batting average', formatRatio(s.battingAverage)),
              ('Balls faced', '${s.ballsFaced}'),
              ('Batting strike rate', formatRatio(s.battingStrikeRate)),
              ('Hundreds', '${s.hundreds}'),
              ('Fifties', '${s.fifties}'),
              ('Fours', '${s.fours}'),
              ('Sixes', '${s.sixes}'),
            ]),
            const SectionHeader('Bowling'),
            StatTable(rows: [
              ('Bowling innings', '${s.bowlingInnings}'),
              ('Overs', formatOvers(s.ballsBowled)),
              ('Maidens', '${s.maidens}'),
              ('Runs conceded', '${s.runsConceded}'),
              ('Wickets', '${s.wickets}'),
              (
                'Best bowling',
                s.bestBowling == null
                    ? '–'
                    : formatBowling(s.bestBowling!.performance)
              ),
              ('Bowling average', formatRatio(s.bowlingAverage)),
              ('Economy', formatRatio(s.economy)),
              ('Bowling strike rate', formatRatio(s.bowlingStrikeRate)),
              ('Five-wicket hauls', '${s.fiveWickets}'),
            ]),
            const SectionHeader('Fielding'),
            StatTable(rows: [
              ('Catches', '${s.catches}'),
              ('Stumpings', '${s.stumpings}'),
              ('Run outs', '${s.runOuts}'),
            ]),
          ],
        );
      },
    );
  }
}
