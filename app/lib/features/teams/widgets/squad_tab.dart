import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/open_link.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/team.dart';
import '../../../data/models/team_member.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../domain/links.dart';
import '../../../domain/team_messages.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/session_provider.dart';
import 'invite_sheet.dart';

class SquadTab extends ConsumerStatefulWidget {
  const SquadTab({super.key, required this.team});

  final Team team;

  @override
  ConsumerState<SquadTab> createState() => _SquadTabState();
}

class _SquadTabState extends ConsumerState<SquadTab> {
  PlayerRole? _filter;

  Future<void> _invite() async {
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => InviteSheet(teamId: widget.team.id),
    );
    if (name != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Invite sent to $name')));
    }
  }

  Future<void> _remove(TeamMember m) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${m.name}?'),
        content: const Text('They are also taken out of the playing XI.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Keep')),
          TextButton(
            key: const Key('confirm-remove'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(appActionsProvider).removeMember(widget.team.id, m.userId);
      messenger.showSnackBar(SnackBar(content: Text('${m.name} removed')));
    } on RuleViolationException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final team = widget.team;
    final userId = ref.watch(sessionProvider).user?.id;
    final canManage = team.canManage(userId);
    final shown = [
      for (final m in team.members)
        if (_filter == null || m.primaryRole == _filter) m
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (canManage)
          OutlinedButton.icon(
            key: const Key('invite-player'),
            onPressed: _invite,
            icon: const Icon(Icons.person_add_alt),
            label: const Text('Invite player'),
          ),
        SectionHeader('Members (${team.members.length})'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final r in <PlayerRole?>[null, ...PlayerRole.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: Key('role-filter-${r?.name ?? 'all'}'),
                    label: Text(r?.label ?? 'All'),
                    selected: _filter == r,
                    onSelected: (_) => setState(() => _filter = r),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No players with this role.'),
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _tile(shown[i], userId: userId, canManage: canManage),
                ],
              ],
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _tile(TeamMember m, {String? userId, required bool canManage}) {
    final team = widget.team;
    final isMe = m.userId == userId;
    final details = [
      if (m.jersey != null) '#${m.jersey}',
      m.primaryRole.label,
      if (m.bowlingStyle.isNotEmpty) m.bowlingStyle,
    ].join(' · ');
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        child: Text(m.name.characters.first),
      ),
      title: Text(isMe ? '${m.name} (you)' : m.name),
      subtitle: Text(details),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (m.role != TeamRole.player)
            StatusChip(m.role == TeamRole.captain ? 'C' : 'VC',
                color: AppColors.red),
          if (canManage && !isMe && m.phone.isNotEmpty)
            IconButton(
              key: Key('whatsapp-${m.userId}'),
              tooltip: 'WhatsApp ${m.name}',
              icon: const Icon(Icons.chat_outlined, color: AppColors.green),
              onPressed: () {
                final message = greetingMessage(team, m.name);
                openLink(context, ref, whatsAppUri(message, phone: m.phone),
                    fallbackText: message);
              },
            ),
          if (canManage && !isMe && m.userId != team.captainId)
            PopupMenuButton<String>(
              key: Key('member-menu-${m.userId}'),
              onSelected: (_) => _remove(m),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'remove', child: Text('Remove from team')),
              ],
            )
          else
            const SizedBox(width: 12),
        ],
      ),
    );
  }
}
