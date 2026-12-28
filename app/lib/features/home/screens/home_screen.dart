import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/team.dart';
import '../../../providers/data_providers.dart';
import '../widgets/overview_tab.dart';
import '../widgets/player_header.dart';
import '../widgets/records_tab.dart';
import '../widgets/stats_tab.dart';

/// The player's own page and the landing page after login.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: const Text('CricNation')),
        body: AsyncValueView(
          value: ref.watch(myProfileProvider),
          onRetry: () => ref.invalidate(myProfileProvider),
          data: (profile) => AsyncValueView(
            value: ref.watch(myTeamsProvider),
            onRetry: () => ref.invalidate(myTeamsProvider),
            data: (teams) {
              Team? primary;
              for (final t in teams) {
                if (t.id == profile.primaryTeamId) primary = t;
              }
              return Column(
                children: [
                  PlayerHeader(profile: profile, team: primary),
                  const TabBar(tabs: [
                    Tab(key: Key('tab-overview'), text: 'Overview'),
                    Tab(key: Key('tab-stats'), text: 'Stats'),
                    Tab(key: Key('tab-records'), text: 'Records'),
                  ]),
                  Expanded(
                    child: TabBarView(children: [
                      PlayerOverviewTab(profile: profile, teams: teams),
                      PlayerStatsTab(teams: teams),
                      PlayerRecordsTab(
                          team: primary ?? teams.firstOrNull),
                    ]),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
