import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/dates.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/team.dart';
import '../../../domain/stats.dart';
import '../../../providers/data_providers.dart';
import 'stat_table.dart';

String _against(StatLine l) =>
    'vs ${l.fixture.opponent}, ${formatDay(l.fixture.startAt)}';

/// Personal bests, then the leaders of [team].
class PlayerRecordsTab extends ConsumerWidget {
  const PlayerRecordsTab({super.key, this.team});

  final Team? team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(myStatLinesProvider),
      onRetry: () => ref.invalidate(myStatLinesProvider),
      data: (lines) {
        final s = CareerStats(lines);
        final high = s.highest;
        final best = s.bestBowling;
        final t = team;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (lines.isEmpty)
              const Text('No records yet. They appear as figures are added.'),
            const SectionHeader('Personal bests'),
            StatTable(rows: [
              (
                'Best score',
                high == null
                    ? '–'
                    : '${formatScore(high.performance)} ${_against(high)}'
              ),
              (
                'Best figures',
                best == null
                    ? '–'
                    : '${formatBowling(best.performance)} ${_against(best)}'
              ),
            ]),
            const SectionHeader('Milestones'),
            StatTable(rows: [
              ('Hundreds', '${s.hundreds}'),
              ('Fifties', '${s.fifties}'),
              ('Ducks', '${s.ducks}'),
              ('Five-wicket hauls', '${s.fiveWickets}'),
              ('Sixes hit', '${s.sixes}'),
              ('Catches taken', '${s.catches}'),
            ]),
            if (t != null) ...[
              SectionHeader('${t.name} leaders'),
              AsyncValueView(
                value: ref.watch(teamStatLinesProvider(t.id)),
                onRetry: () => ref.invalidate(teamStatLinesProvider(t.id)),
                data: (byPlayer) => _Leaders(team: t, byPlayer: byPlayer),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Leaders extends StatelessWidget {
  const _Leaders({required this.team, required this.byPlayer});

  final Team team;
  final Map<String, List<StatLine>> byPlayer;

  @override
  Widget build(BuildContext context) {
    // Current squad only.
    final squad = [
      for (final m in team.members)
        if (byPlayer[m.userId] != null) (m.name, CareerStats(byPlayer[m.userId]!))
    ];

    String leader(int Function(CareerStats) value, String Function(int) show) {
      (String, int)? top;
      for (final (name, s) in squad) {
        final v = value(s);
        if (v > 0 && (top == null || v > top.$2)) top = (name, v);
      }
      return top == null ? '–' : '${top.$1}, ${show(top.$2)}';
    }

    return StatTable(rows: [
      ('Most runs', leader((s) => s.runs, (v) => '$v')),
      ('Most wickets', leader((s) => s.wickets, (v) => '$v')),
      ('Most catches', leader((s) => s.catches, (v) => '$v')),
      (
        'Top score',
        leader((s) => s.highest?.performance.runs ?? 0, (v) => '$v')
      ),
    ]);
  }
}
