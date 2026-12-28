import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_placeholder_image.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/picture.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';

class TeamListScreen extends ConsumerWidget {
  const TeamListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(myTeamsProvider);
    final userId = ref.watch(sessionProvider).user?.id;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My teams'),
        actions: [
          TextButton.icon(
            key: const Key('join-team'),
            onPressed: () => context.push(AppRoutes.teamJoin),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.group_add_outlined),
            label: const Text('Join with code'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('create-team'),
        onPressed: () => context.push(AppRoutes.teamNew),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Create team'),
      ),
      body: AsyncValueView(
        value: teams,
        onRetry: () => ref.invalidate(myTeamsProvider),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.groups_outlined,
              title: 'No teams yet',
              message: 'Create a team to start booking grounds.',
              actionLabel: 'Create team',
              onAction: () => context.push(AppRoutes.teamNew),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final t = list[i];
              final isCaptain = t.captainId == userId;
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push(AppRoutes.team(t.id)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        if (t.logoPath != null)
                          RoundPicture(
                            path: t.logoPath,
                            fallback: t.name,
                            radius: 28,
                          )
                        else
                          AppPlaceholderImage(
                            name: t.name,
                            height: 56,
                            width: 56,
                            showName: false,
                            iconSize: 26,
                            borderRadius: 28,
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.name, style: theme.textTheme.titleMedium),
                              Text(
                                '${t.members.length} players'
                                '${t.homeArea.isEmpty ? '' : ' · ${t.homeArea}'}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (isCaptain)
                          const StatusChip('Captain', color: AppColors.red),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
