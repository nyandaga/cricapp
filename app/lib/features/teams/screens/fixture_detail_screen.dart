import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/open_link.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/team.dart';
import '../../../data/models/team_member.dart';
import '../../../domain/fixtures.dart';
import '../../../domain/links.dart';
import '../../../domain/scoring.dart';
import '../../../domain/stats.dart';
import '../../../domain/team_messages.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';
import '../widgets/location_buttons.dart';
import '../widgets/matches_tab.dart';
import '../widgets/scorecard.dart';

class FixtureDetailScreen extends ConsumerWidget {
  const FixtureDetailScreen(
      {super.key, required this.teamId, required this.fixtureId});

  final String teamId;
  final String fixtureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Match')),
      body: AsyncValueView(
        value: ref.watch(teamProvider(teamId)),
        onRetry: () => ref.invalidate(teamProvider(teamId)),
        data: (team) => AsyncValueView(
          value: ref.watch(fixtureProvider(fixtureId)),
          onRetry: () => ref.invalidate(fixtureProvider(fixtureId)),
          data: (f) => AsyncValueView(
            value: ref.watch(availabilityProvider(fixtureId)),
            onRetry: () => ref.invalidate(availabilityProvider(fixtureId)),
            data: (answers) =>
                _Body(team: team, fixture: f, answers: answers),
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body(
      {required this.team, required this.fixture, required this.answers});

  final Team team;
  final Fixture fixture;
  final Map<String, Rsvp> answers;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this match?'),
        content: const Text(
            'Availability for it is lost. Any ground booking stays.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Keep')),
          TextButton(
            key: const Key('confirm-delete-match'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    // Leave first so the page does not reload a match that is gone.
    final actions = ref.read(appActionsProvider);
    context.pop();
    await actions.deleteFixture(fixture.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userId = ref.watch(sessionProvider).user?.id;
    final canManage = team.canManage(userId);
    final counts =
        countReplies(team.members.map((m) => m.userId), answers);
    final booking = fixture.bookingId == null
        ? null
        : ref.watch(bookingProvider(fixture.bookingId!)).asData?.value;
    final f = fixture;
    final scoring = ref.watch(scoringProvider(f.id)).asData?.value;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('vs ${f.opponent}', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          [
            '${formatDay(f.startAt)} · ${formatMinutes(f.startAt.hour * 60 + f.startAt.minute)}',
            f.venueName,
            '${f.format} · ${f.isHome ? 'Home' : 'Away'}',
            if (f.feePaise > 0) 'Fee ${formatPaise(f.feePaise)} per player',
          ].join('\n'),
        ),
        LocationButtons(
          name: f.venueName,
          address: f.venueAddress,
          mapLink: f.mapLink,
          keySuffix: 'match',
        ),
        if (booking?.status == BookingStatus.cancelled)
          Card(
            color: AppColors.red.withValues(alpha: 0.08),
            child: const ListTile(
              leading: Icon(Icons.warning_amber, color: AppColors.red),
              title: Text('The ground booking for this match was cancelled.'),
            ),
          ),
        if (canManage)
          Wrap(
            spacing: 8,
            children: [
              for (final s in FixtureStatus.values)
                ChoiceChip(
                  key: Key('status-${s.name}'),
                  label: Text(s.label),
                  selected: f.status == s,
                  onSelected: (_) => ref
                      .read(appActionsProvider)
                      .setFixtureStatus(f.id, s),
                ),
            ],
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(f.status.label),
              backgroundColor:
                  fixtureStatusColor(f.status).withValues(alpha: 0.12),
            ),
          ),
        if (canManage && f.feePaise > 0)
          OutlinedButton.icon(
            key: const Key('collect-fee'),
            onPressed: () => context
                .push(AppRoutes.feeNew(team.id, fixtureId: f.id)),
            icon: const Icon(Icons.currency_rupee),
            label: const Text('Collect match fee'),
          ),
        const SectionHeader('Scoring'),
        if (scoring != null) ...[
          Builder(builder: (context) {
            final state = MatchState(scoring);
            final result = matchResult(scoring, state,
                homeName: team.name, awayName: f.opponent);
            return Text(
              result?.text ??
                  'In progress: ${scoreText(state.current)}',
              key: const Key('score-line'),
              style: theme.textTheme.titleMedium,
            );
          }),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('open-scorecard'),
            onPressed: () => context.push(AppRoutes.matchScore(team.id, f.id)),
            icon: const Icon(Icons.scoreboard_outlined),
            label: const Text('View scorecard'),
          ),
        ] else if (canManage && f.status != FixtureStatus.declined)
          FilledButton.icon(
            key: const Key('start-scoring'),
            onPressed: () => context.push(AppRoutes.scoreSetup(team.id, f.id)),
            icon: const Icon(Icons.sports_cricket),
            label: const Text('Start scoring'),
          )
        else
          const Text('Not scored yet.'),
        if (scoring == null && canRecordFigures(f, ref.watch(nowProvider)))
          Scorecard(team: team, fixture: f, userId: userId),
        _TeamSheet(
            team: team, fixture: f, answers: answers, canManage: canManage),
        const SectionHeader('Availability'),
        Text(
          '${counts.available} available · ${counts.maybe} maybe · '
          '${counts.out} out · ${counts.noReply} no reply',
          key: const Key('reply-counts'),
        ),
        const SizedBox(height: 8),
        if (canManage)
          OutlinedButton.icon(
            key: const Key('post-poll'),
            onPressed: () {
              final message = pollMessage(team, f);
              openLink(context, ref, whatsAppUri(message),
                  fallbackText: message);
            },
            icon: const Icon(Icons.how_to_vote_outlined),
            label: const Text('Post poll to group'),
          ),
        const SizedBox(height: 8),
        for (final m in team.members)
          _ReplyRow(
            team: team,
            fixture: f,
            member: m,
            answer: answers[m.userId],
            isMe: m.userId == userId,
            canManage: canManage,
          ),
        if (canManage) ...[
          const SizedBox(height: 16),
          TextButton.icon(
            key: const Key('delete-match'),
            onPressed: () => _delete(context, ref),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete match'),
          ),
        ],
      ],
    );
  }
}

class _TeamSheet extends ConsumerWidget {
  const _TeamSheet({
    required this.team,
    required this.fixture,
    required this.answers,
    required this.canManage,
  });

  final Team team;
  final Fixture fixture;
  final Map<String, Rsvp> answers;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(matchXiProvider(fixture.id)).asData?.value;
    final complete = saved != null && saved.starters.length == 11;
    final outButPicked = [
      for (final e in saved?.entries ?? const [])
        if (answers[e.userId] == Rsvp.out) team.memberById(e.userId)?.name
    ].nonNulls;
    final message =
        complete ? teamSheetMessage(team, fixture, saved) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Team sheet'),
        if (message == null)
          Text(saved == null
              ? 'No XI picked for this match yet.'
              : 'The XI has ${saved.starters.length} of 11 players.')
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(message, key: const Key('team-sheet')),
            ),
          ),
        if (outButPicked.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Picked but marked Out: ${outButPicked.join(', ')}',
                style: const TextStyle(color: AppColors.red)),
          ),
        if (canManage) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('pick-xi'),
            onPressed: () =>
                context.push(AppRoutes.matchXi(team.id, fixture.id)),
            icon: const Icon(Icons.format_list_numbered),
            label: Text(saved == null ? 'Pick XI' : 'Edit XI'),
          ),
          if (message != null) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const Key('send-sheet'),
              onPressed: () => openLink(context, ref, whatsAppUri(message),
                  fallbackText: message),
              icon: const Icon(Icons.send),
              label: const Text('Send to group'),
            ),
          ],
        ],
      ],
    );
  }
}

class _ReplyRow extends ConsumerWidget {
  const _ReplyRow({
    required this.team,
    required this.fixture,
    required this.member,
    required this.answer,
    required this.isMe,
    required this.canManage,
  });

  final Team team;
  final Fixture fixture;
  final TeamMember member;
  final Rsvp? answer;
  final bool isMe;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canSet = isMe || canManage;
    final nudge = canManage && !isMe && answer == null && member.phone.isNotEmpty;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(isMe ? '${member.name} (you)' : member.name,
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                if (nudge)
                  TextButton(
                    key: Key('nudge-${member.userId}'),
                    onPressed: () {
                      final message =
                          nudgeMessage(team, fixture, member.name);
                      openLink(context, ref,
                          whatsAppUri(message, phone: member.phone),
                          fallbackText: message);
                    },
                    child: const Text('Nudge'),
                  )
                else
                  Text(answer?.label ?? 'No reply',
                      style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            if (canSet)
              Wrap(
                spacing: 8,
                children: [
                  for (final r in Rsvp.values)
                    ChoiceChip(
                      key: Key('rsvp-${member.userId}-${r.name}'),
                      label: Text(r.label),
                      selected: answer == r,
                      // Tapping the selected answer clears it.
                      onSelected: (on) => ref
                          .read(appActionsProvider)
                          .setAvailability(
                              fixture.id, member.userId, on ? r : null),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
