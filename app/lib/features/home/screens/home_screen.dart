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
import '../../../providers/data_providers.dart';
import '../../../providers/ground_providers.dart';
import '../../../providers/session_provider.dart';
import '../../grounds/widgets/ground_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).user;
    final bookings = ref.watch(myBookingsProvider);
    final recommended = ref.watch(recommendedGroundsProvider);
    final teams = ref.watch(myTeamsProvider);
    final now = ref.watch(nowProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('CricNation')),
      body: RefreshIndicator(
        onRefresh: () async => ref.read(dataRevisionProvider.notifier).bump(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Hi ${user?.firstName ?? 'there'}',
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800, color: AppColors.primary)),
            const SizedBox(height: 4),
            Text('Ready for your next match?', style: theme.textTheme.bodyLarge),
            const SectionHeader('Your next booking'),
            AsyncValueView(
              value: bookings,
              onRetry: () => ref.invalidate(myBookingsProvider),
              data: (list) {
                final upcoming = list
                    .where((b) => b.blocksSession && b.endAt.isAfter(now))
                    .toList()
                  ..sort((a, b) => a.startAt.compareTo(b.startAt));
                if (upcoming.isEmpty) {
                  return const _NoUpcomingCard();
                }
                return _NextBookingCard(booking: upcoming.first, now: now);
              },
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('home-book-ground'),
              onPressed: () => context.go(AppRoutes.grounds),
              icon: const Icon(Icons.stadium),
              label: const Text('Book a ground'),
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
            const SectionHeader('Your teams'),
            AsyncValueView(
              value: teams,
              onRetry: () => ref.invalidate(myTeamsProvider),
              data: (list) => list.isEmpty
                  ? OutlinedButton(
                      onPressed: () => context.go(AppRoutes.teamNew),
                      child: const Text('Create your first team'),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in list)
                          ActionChip(
                            avatar: const Icon(Icons.groups, size: 18),
                            label: Text(t.name),
                            onPressed: () => context.go(AppRoutes.team(t.id)),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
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
