import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/match_performance.dart';
import '../../../data/models/team.dart';
import '../../../domain/stats.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';

String _summary(MatchPerformance p) {
  final parts = [
    if (p.batted) '${formatScore(p)} (${p.ballsFaced})',
    if (p.bowled) '${formatBowling(p)} (${formatOvers(p.ballsBowled)})',
    if (p.catches + p.stumpings + p.runOuts > 0)
      '${p.catches} ct, ${p.stumpings} st, ${p.runOuts} ro',
  ];
  return parts.isEmpty ? 'Played' : parts.join(' · ');
}

/// Result and each player's figures, shown once the match has started.
class Scorecard extends ConsumerWidget {
  const Scorecard(
      {super.key, required this.team, required this.fixture, this.userId});

  final Team team;
  final Fixture fixture;
  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = team.canManage(userId);
    final saved =
        ref.watch(matchPerformancesProvider(fixture.id)).asData?.value ??
            const <MatchPerformance>[];
    final byPlayer = {for (final p in saved) p.userId: p};
    // Your own row first.
    final members = [
      ...team.members.where((m) => m.userId == userId),
      ...team.members.where((m) => m.userId != userId),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Match figures (without scoring)'),
        if (canManage)
          Wrap(
            spacing: 8,
            children: [
              for (final r in MatchResult.values)
                ChoiceChip(
                  key: Key('result-${r.name}'),
                  label: Text(r.label),
                  selected: fixture.result == r,
                  onSelected: (_) => ref
                      .read(appActionsProvider)
                      .setMatchResult(fixture.id, r),
                ),
            ],
          )
        else
          Text('Result: ${fixture.result?.label ?? 'not entered'}'),
        for (final m in members)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(m.userId == userId ? '${m.name} (you)' : m.name),
            subtitle: Text(byPlayer[m.userId] == null
                ? 'No figures'
                : _summary(byPlayer[m.userId]!)),
            trailing: canManage || m.userId == userId
                ? TextButton(
                    key: Key('figures-${m.userId}'),
                    onPressed: () => context.push(AppRoutes.matchFigures(
                        team.id, fixture.id, m.userId)),
                    child: Text(byPlayer[m.userId] == null ? 'Add' : 'Edit'),
                  )
                : null,
          ),
      ],
    );
  }
}
