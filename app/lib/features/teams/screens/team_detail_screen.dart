import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/team.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';
import '../widgets/fees_tab.dart';
import '../widgets/matches_tab.dart';
import '../widgets/overview_tab.dart';
import '../widgets/squad_tab.dart';

/// Tab positions on the team page.
enum TeamTab { overview, squad, matches, fees }

class TeamDetailScreen extends ConsumerWidget {
  const TeamDetailScreen({
    super.key,
    required this.teamId,
    this.initialTab = TeamTab.overview,
  });

  final String teamId;
  final TeamTab initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final team = ref.watch(teamProvider(teamId));
    final userId = ref.watch(sessionProvider).user?.id;
    final Team? loaded = team.asData?.value;
    return DefaultTabController(
      length: TeamTab.values.length,
      initialIndex: initialTab.index,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loaded?.name ?? 'Team'),
          actions: [
            if (loaded != null && loaded.canManage(userId))
              IconButton(
                key: const Key('edit-team'),
                tooltip: 'Edit team',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push(AppRoutes.teamEdit(teamId)),
              ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Squad'),
              Tab(text: 'Matches'),
              Tab(text: 'Fees'),
            ],
          ),
        ),
        body: AsyncValueView(
          value: team,
          onRetry: () => ref.invalidate(teamProvider(teamId)),
          data: (t) => TabBarView(
            children: [
              OverviewTab(team: t),
              SquadTab(team: t),
              MatchesTab(team: t),
              FeesTab(team: t),
            ],
          ),
        ),
      ),
    );
  }
}
