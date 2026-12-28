import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_placeholder_image.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/player_profile.dart';
import '../../../data/models/team.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/ground_providers.dart';
import '../../grounds/widgets/ground_card.dart';

class PlayerOverviewTab extends ConsumerWidget {
  const PlayerOverviewTab(
      {super.key, required this.profile, required this.teams});

  final PlayerProfile profile;
  final List<Team> teams;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    final recommended = ref.watch(recommendedGroundsProvider);
    final now = ref.watch(nowProvider);

    final upcoming = [
      for (final t in teams)
        for (final f in ref.watch(fixturesProvider(t.id)).asData?.value ??
            const <Fixture>[])
          if (f.startAt.isAfter(now) && f.status != FixtureStatus.declined &&
              f.result == null)
            (t, f)
    ]..sort((a, b) => a.$2.startAt.compareTo(b.$2.startAt));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (profile.needsPhotoOrTeam)
          Card(
            color: AppColors.sand,
            child: ListTile(
              key: const Key('complete-profile'),
              leading: const Icon(Icons.add_a_photo_outlined),
              title: const Text('Add your photo and primary team'),
              subtitle: const Text('Your header takes the team colours.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(AppRoutes.homeDetails),
            ),
          ),
        const SectionHeader('Upcoming matches'),
        if (upcoming.isEmpty)
          const Text('No upcoming matches.')
        else
          for (final (team, f) in upcoming)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                key: Key('upcoming-${f.id}'),
                title: Text('vs ${f.opponent}'),
                subtitle: Text(
                    '${formatDay(f.startAt)} · ${formatMinutes(f.startAt.hour * 60 + f.startAt.minute)}\n'
                    '${f.venueName}\n${team.name}'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(AppRoutes.match(team.id, f.id)),
              ),
            ),
        const SectionHeader('Your next booking'),
        AsyncValueView(
          value: bookings,
          onRetry: () => ref.invalidate(myBookingsProvider),
          data: (list) {
            final next = list
                .where((b) => b.blocksSession && b.endAt.isAfter(now))
                .toList()
              ..sort((a, b) => a.startAt.compareTo(b.startAt));
            if (next.isEmpty) return const _NoUpcomingCard();
            return _NextBookingCard(booking: next.first, now: now);
          },
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('home-book-ground'),
          onPressed: () => context.go(AppRoutes.grounds),
          icon: const Icon(Icons.stadium),
          label: const Text('Book a ground'),
        ),
        const SectionHeader('Your teams'),
        if (teams.isEmpty)
          OutlinedButton(
            onPressed: () => context.go(AppRoutes.teamNew),
            child: const Text('Create your first team'),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in teams)
                ActionChip(
                  avatar: CircleAvatar(backgroundColor: Color(t.colour)),
                  label: Text(t.name),
                  onPressed: () => context.go(AppRoutes.team(t.id)),
                ),
            ],
          ),
        const SectionHeader('Recommended for you'),
        SizedBox(
          height: 190,
          child: AsyncValueView(
            value: recommended,
            onRetry: () => ref.invalidate(recommendedGroundsProvider),
            data: (list) => ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => GroundMiniCard(
                data: list[i],
                onTap: () => context.go(AppRoutes.ground(list[i].ground.id)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NextBookingCard extends StatelessWidget {
  const _NextBookingCard({required this.booking, required this.now});

  final Booking booking;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const Key('next-booking-card'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(AppRoutes.booking(booking.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              AppPlaceholderImage(
                  name: booking.groundName,
                  height: 72,
                  width: 72,
                  showName: false,
                  iconSize: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.groundName, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text('${formatDay(booking.date)} · ${booking.sessionName}'),
                    Text(booking.teamName, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(relativeDay(booking.date, now),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(color: AppColors.red)),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoUpcomingCard extends StatelessWidget {
  const _NoUpcomingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(children: [
          Icon(Icons.event_available),
          SizedBox(width: 12),
          Expanded(child: Text('No upcoming bookings. Find a ground and book a session.')),
        ]),
      ),
    );
  }
}
