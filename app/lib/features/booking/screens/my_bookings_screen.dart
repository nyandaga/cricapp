import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/booking.dart';
import '../../../providers/data_providers.dart';
import '../widgets/booking_widgets.dart';

enum _Tab { upcoming, past, cancelled }

_Tab _tabFor(Booking b, DateTime now) {
  switch (b.status) {
    case BookingStatus.cancelled:
    case BookingStatus.expired:
      return _Tab.cancelled;
    case BookingStatus.completed:
    case BookingStatus.noShow:
      return _Tab.past;
    case BookingStatus.pendingPayment:
    case BookingStatus.confirmed:
      return b.endAt.isAfter(now) ? _Tab.upcoming : _Tab.past;
  }
}

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    final now = ref.watch(nowProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My bookings'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: AsyncValueView(
          value: bookings,
          onRetry: () => ref.invalidate(myBookingsProvider),
          data: (all) => TabBarView(
            children: [
              for (final tab in _Tab.values)
                _BookingList(
                  tab: tab,
                  bookings: all.where((b) => _tabFor(b, now) == tab).toList()
                    ..sort((a, b) => tab == _Tab.upcoming
                        ? a.startAt.compareTo(b.startAt)
                        : b.startAt.compareTo(a.startAt)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({required this.tab, required this.bookings});

  final _Tab tab;
  final List<Booking> bookings;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return switch (tab) {
        _Tab.upcoming => EmptyState(
            icon: Icons.event_available,
            title: 'No upcoming bookings',
            message: 'Find a ground and book your next match.',
            actionLabel: 'Browse grounds',
            onAction: () => context.go(AppRoutes.grounds),
          ),
        _Tab.past => const EmptyState(
            icon: Icons.history,
            title: 'No past bookings yet',
            message: 'Completed matches show up here.',
          ),
        _Tab.cancelled => const EmptyState(
            icon: Icons.event_busy,
            title: 'No cancelled bookings',
          ),
      };
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) => BookingTile(
        booking: bookings[i],
        onTap: () => context.push(AppRoutes.booking(bookings[i].id)),
      ),
    );
  }
}
