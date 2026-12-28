import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/open_link.dart';
import '../../../domain/links.dart';
import '../../../domain/score_share.dart';
import '../../../domain/scoring.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/session_provider.dart';
import '../widgets/commentary_tab.dart';
import '../widgets/match_data.dart';
import '../widgets/scorecard_tab.dart';
import '../widgets/summary_tab.dart';

/// Summary, Scorecard and Commentary of a scored match.
class MatchCentreScreen extends ConsumerWidget {
  const MatchCentreScreen({
    super.key,
    required this.teamId,
    required this.fixtureId,
  });

  final String teamId;
  final String fixtureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(sessionProvider).user?.id;
    return MatchData(
      teamId: teamId,
      fixtureId: fixtureId,
      builder: (team, fixture, scoring) {
        if (scoring == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Scorecard')),
            body: const EmptyState(
              icon: Icons.scoreboard_outlined,
              title: 'Not scored yet',
              message: 'Start scoring from the match page.',
            ),
          );
        }
        final state = MatchState(scoring);
        final canManage = team.canManage(userId);
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text('vs ${fixture.opponent}'),
              actions: [
                IconButton(
                  key: const Key('share-score'),
                  tooltip: 'Share score on WhatsApp',
                  onPressed: () {
                    final message = scoreMessage(
                      scoring,
                      state,
                      homeName: team.name,
                      awayName: fixture.opponent,
                    );
                    openLink(
                      context,
                      ref,
                      whatsAppUri(message),
                      fallbackText: message,
                    );
                  },
                  icon: const Icon(Icons.share),
                ),
                if (canManage)
                  IconButton(
                    key: const Key('delete-score'),
                    tooltip: 'Delete scoring',
                    onPressed: () => _delete(context, ref, state.finished),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
              bottom: const TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicatorColor: AppColors.amber,
                tabs: [
                  Tab(key: Key('tab-summary'), text: 'Summary'),
                  Tab(key: Key('tab-scorecard'), text: 'Scorecard'),
                  Tab(key: Key('tab-commentary'), text: 'Commentary'),
                ],
              ),
            ),
            floatingActionButton: canManage
                ? FloatingActionButton.extended(
                    key: const Key('continue-scoring'),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    onPressed: () =>
                        context.push(AppRoutes.scorer(team.id, fixture.id)),
                    icon: Icon(
                      state.finished ? Icons.edit : Icons.sports_cricket,
                    ),
                    label: Text(state.finished ? 'Correct score' : 'Score'),
                  )
                : null,
            body: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                  children: [
                    ScoreSummary(
                      scoring: scoring,
                      state: state,
                      homeName: team.name,
                      awayName: fixture.opponent,
                    ),
                  ],
                ),
                ScorecardTab(
                  scoring: scoring,
                  state: state,
                  homeName: team.name,
                  awayName: fixture.opponent,
                ),
                CommentaryTab(state: state),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    bool finished,
  ) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete the scoring?'),
        content: Text(
          finished
              ? 'The ball-by-ball record is lost. The result and figures stay.'
              : 'The ball-by-ball record is lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            key: const Key('confirm-delete-score'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final actions = ref.read(appActionsProvider);
    context.pop();
    await actions.deleteScoring(fixtureId);
  }
}
