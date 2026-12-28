import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_placeholder_image.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/open_link.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/playing_xi.dart';
import '../../../data/models/team.dart';
import '../../../domain/fees.dart';
import '../../../domain/fixtures.dart';
import '../../../domain/links.dart';
import '../../../domain/team_messages.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';
import '../screens/team_detail_screen.dart';
import 'fees_tab.dart';
import 'matches_tab.dart';

class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key, required this.team});

  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final canManage = team.canManage(ref.watch(sessionProvider).user?.id);
    final xi = ref.watch(playingXiProvider(team.id));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            AppPlaceholderImage(
                name: team.name,
                height: 64,
                width: 64,
                showName: false,
                iconSize: 30,
                borderRadius: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(team.name, style: theme.textTheme.headlineSmall),
                  Text(
                      [
                        if (team.shortName.isNotEmpty) team.shortName,
                        '${team.members.length} players',
                        if (team.homeArea.isNotEmpty) team.homeArea,
                      ].join(' · '),
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            title: Text('Join code  ${team.joinCode}'),
            subtitle: const Text('Players enter this to join the team.'),
            trailing: canManage
                ? IconButton(
                    key: const Key('share-code'),
                    tooltip: 'Share on WhatsApp',
                    icon: const Icon(Icons.share),
                    onPressed: () {
                      final message = inviteMessage(team);
                      openLink(context, ref, whatsAppUri(message),
                          fallbackText: message);
                    },
                  )
                : null,
          ),
        ),
        const SectionHeader('Next match'),
        _NextMatch(team: team),
        SectionHeader('Match fees',
            actionLabel: 'View',
            onAction: () => DefaultTabController.of(context)
                .animateTo(TeamTab.fees.index)),
        FeeSummary(
            totals: feeTotals(
                ref.watch(duesProvider(team.id)).asData?.value ?? const [])),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            key: const Key('team-grounds'),
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Team grounds'),
            subtitle: const Text('Addresses and directions'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.teamGrounds(team.id)),
          ),
        ),
        SectionHeader('Default playing XI',
            actionLabel: canManage ? 'Edit' : null,
            onAction: () => context.push(AppRoutes.teamXi(team.id))),
        AsyncValueView(
          value: xi,
          onRetry: () => ref.invalidate(playingXiProvider(team.id)),
          data: (x) => XiSummary(team: team, xi: x, canManage: canManage),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _NextMatch extends ConsumerWidget {
  const _NextMatch({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(fixturesProvider(team.id)),
      onRetry: () => ref.invalidate(fixturesProvider(team.id)),
      data: (all) {
        final next = nextFixture(all, ref.watch(nowProvider));
        if (next == null) return const Text('No matches planned.');
        final answers =
            ref.watch(availabilityProvider(next.id)).asData?.value;
        String? footer;
        if (answers != null) {
          final c =
              countReplies(team.members.map((m) => m.userId), answers);
          footer = '${c.available} in · ${c.maybe} maybe · '
              '${c.noReply} yet to reply';
        }
        return FixtureCard(fixture: next, footer: footer);
      },
    );
  }
}

class XiSummary extends StatelessWidget {
  const XiSummary(
      {super.key, required this.team, required this.xi, required this.canManage});

  final Team team;
  final PlayingXi xi;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final starters = xi.starters;
    if (starters.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('No playing XI saved yet.'),
              if (canManage) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.push(AppRoutes.teamXi(team.id)),
                  child: const Text('Set playing XI'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final e in starters)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(width: 28, child: Text('${e.battingOrder}.')),
                    Expanded(
                        child: Text(
                            team.memberById(e.userId)?.name ?? e.userId)),
                    if (e.isCaptain)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: StatusChip('C', color: AppColors.red),
                      ),
                    if (e.isKeeper)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: StatusChip('WK', color: AppColors.blue),
                      ),
                  ],
                ),
              ),
            if (xi.substitutes.isNotEmpty) ...[
              const Divider(),
              Text(
                'Substitutes: ${xi.substitutes.map((e) => team.memberById(e.userId)?.name ?? e.userId).join(', ')}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
