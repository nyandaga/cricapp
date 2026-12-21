import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_placeholder_image.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/playing_xi.dart';
import '../../../data/models/team.dart';
import '../../../data/models/team_member.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';
import '../widgets/invite_sheet.dart';

class TeamDetailScreen extends ConsumerWidget {
  const TeamDetailScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final team = ref.watch(teamProvider(teamId));
    return Scaffold(
      appBar: AppBar(title: const Text('Team')),
      body: AsyncValueView(
        value: team,
        onRetry: () => ref.invalidate(teamProvider(teamId)),
        data: (t) => _Body(team: t),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userId = ref.watch(sessionProvider).user?.id;
    final me = team.memberById(userId ?? '');
    final canManage = me != null && me.role != TeamRole.player;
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
                      '${team.members.length} players'
                      '${team.homeArea.isEmpty ? '' : ' · ${team.homeArea}'}',
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
        SectionHeader('Default playing XI',
            actionLabel: canManage ? 'Edit' : null,
            onAction: () => context.push(AppRoutes.teamXi(team.id))),
        AsyncValueView(
          value: xi,
          onRetry: () => ref.invalidate(playingXiProvider(team.id)),
          data: (x) => _XiSummary(team: team, xi: x, canManage: canManage),
        ),
        SectionHeader('Members (${team.members.length})'),
        if (canManage)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton.icon(
              key: const Key('invite-player'),
              onPressed: () async {
                final name = await showModalBottomSheet<String>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => InviteSheet(teamId: team.id),
                );
                if (name != null && context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('Invite sent to $name')));
                }
              },
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Invite player'),
            ),
          ),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < team.members.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _MemberTile(member: team.members[i], isMe: team.members[i].userId == userId),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _XiSummary extends StatelessWidget {
  const _XiSummary({required this.team, required this.xi, required this.canManage});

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
                    Expanded(child: Text(team.memberById(e.userId)?.name ?? e.userId)),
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

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member, required this.isMe});

  final TeamMember member;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final styles = [
      if (member.battingStyle.isNotEmpty) member.battingStyle,
      if (member.bowlingStyle.isNotEmpty) member.bowlingStyle,
    ].join(' · ');
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.navy.withValues(alpha: 0.1),
        child: Text(member.name.characters.first),
      ),
      title: Text(isMe ? '${member.name} (you)' : member.name),
      subtitle: Text(styles.isEmpty ? member.primaryRole.label : styles),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (member.role != TeamRole.player)
            StatusChip(member.role.label, color: AppColors.red),
          const SizedBox(height: 2),
          Text(member.primaryRole.label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
