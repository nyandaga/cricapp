import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/team.dart';
import '../../../domain/fixtures.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';

class MatchesTab extends ConsumerWidget {
  const MatchesTab({super.key, required this.team});

  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = team.canManage(ref.watch(sessionProvider).user?.id);
    final now = ref.watch(nowProvider);
    return AsyncValueView(
      value: ref.watch(fixturesProvider(team.id)),
      onRetry: () => ref.invalidate(fixturesProvider(team.id)),
      data: (all) {
        final upcoming = upcomingFixtures(all, now);
        final past = pastFixtures(all, now);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (canManage)
              OutlinedButton.icon(
                key: const Key('add-match'),
                onPressed: () => context.push(AppRoutes.matchNew(team.id)),
                icon: const Icon(Icons.add),
                label: const Text('Add match'),
              ),
            const SectionHeader('Upcoming'),
            if (upcoming.isEmpty) const Text('No matches planned.'),
            for (final f in upcoming) FixtureCard(fixture: f),
            if (past.isNotEmpty) ...[
              const SectionHeader('Played'),
              for (final f in past) FixtureCard(fixture: f),
            ],
          ],
        );
      },
    );
  }
}

Color fixtureStatusColor(FixtureStatus s) => switch (s) {
      FixtureStatus.confirmed => AppColors.green,
      FixtureStatus.pending => AppColors.amber,
      FixtureStatus.declined => AppColors.grey,
    };

class FixtureCard extends StatelessWidget {
  const FixtureCard({super.key, required this.fixture, this.footer});

  final Fixture fixture;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final f = fixture;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: Key('match-${f.id}'),
          onTap: () => context.push(AppRoutes.match(f.teamId, f.id)),
          title: Text('vs ${f.opponent}', style: theme.textTheme.titleMedium),
          subtitle: Text([
            '${formatDay(f.startAt)} · ${formatMinutes(f.startAt.hour * 60 + f.startAt.minute)}',
            '${f.venueName} · ${f.isHome ? 'Home' : 'Away'}',
            ?footer,
          ].join('\n')),
          trailing: StatusChip(f.status.label,
              color: fixtureStatusColor(f.status)),
        ),
      ),
    );
  }
}
