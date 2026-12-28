import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/match_scoring.dart';
import '../../../data/models/team.dart';
import '../../../providers/data_providers.dart';

/// Loads what every scoring screen needs.
class MatchData extends ConsumerWidget {
  const MatchData({
    super.key,
    required this.teamId,
    required this.fixtureId,
    required this.builder,
  });

  final String teamId;
  final String fixtureId;
  final Widget Function(Team, Fixture, MatchScoring?) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(teamProvider(teamId)),
      onRetry: () => ref.invalidate(teamProvider(teamId)),
      data: (team) => AsyncValueView(
        value: ref.watch(fixtureProvider(fixtureId)),
        onRetry: () => ref.invalidate(fixtureProvider(fixtureId)),
        data: (fixture) => AsyncValueView(
          value: ref.watch(scoringProvider(fixtureId)),
          onRetry: () => ref.invalidate(scoringProvider(fixtureId)),
          data: (scoring) => builder(team, fixture, scoring),
        ),
      ),
    );
  }
}

Map<String, String> playerNames(MatchScoring m) => {
  for (final p in [...m.home, ...m.away]) p.id: p.name,
};
