import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/team_ground.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';
import '../widgets/add_ground_sheet.dart';
import '../widgets/location_buttons.dart';

class TeamGroundsScreen extends ConsumerWidget {
  const TeamGroundsScreen({super.key, required this.teamId});

  final String teamId;

  Future<void> _remove(
      BuildContext context, WidgetRef ref, TeamGround g) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${g.name}?'),
        content: const Text('Matches already planned there keep the address.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Keep')),
          TextButton(
            key: const Key('confirm-remove-ground'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await ref.read(appActionsProvider).removeTeamGround(g.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(sessionProvider).user?.id;
    final team = ref.watch(teamProvider(teamId)).asData?.value;
    final canManage = team?.canManage(userId) ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Team grounds')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              key: const Key('add-ground'),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => AddGroundSheet(teamId: teamId),
              ),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add ground'),
            )
          : null,
      body: AsyncValueView(
        value: ref.watch(teamGroundsProvider(teamId)),
        onRetry: () => ref.invalidate(teamGroundsProvider(teamId)),
        data: (grounds) {
          if (grounds.isEmpty) {
            return const EmptyState(
              icon: Icons.location_on_outlined,
              title: 'No saved grounds',
              message: 'Save the places your team plays so everyone can '
                  'find them.',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final g in grounds)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(g.name,
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                            ),
                            if (canManage)
                              IconButton(
                                key: Key('remove-ground-${g.id}'),
                                tooltip: 'Remove ${g.name}',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _remove(context, ref, g),
                              ),
                          ],
                        ),
                        Text(g.address),
                        if (g.notes.isNotEmpty)
                          Text(g.notes,
                              style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        LocationButtons(
                          name: g.name,
                          address: g.address,
                          mapLink: g.mapLink,
                          keySuffix: g.id,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
