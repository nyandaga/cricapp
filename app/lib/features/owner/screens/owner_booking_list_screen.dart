import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/booking.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/owner_providers.dart';
import '../../booking/widgets/booking_widgets.dart';

enum _Filter { upcoming, today, past, cancelled }

class OwnerBookingListScreen extends ConsumerStatefulWidget {
  const OwnerBookingListScreen({super.key});

  @override
  ConsumerState<OwnerBookingListScreen> createState() => _State();
}

class _State extends ConsumerState<OwnerBookingListScreen> {
  _Filter _filter = _Filter.upcoming;

  static const _labels = {
    _Filter.upcoming: 'Upcoming',
    _Filter.today: 'Today',
    _Filter.past: 'Past',
    _Filter.cancelled: 'Cancelled',
  };

  bool _matches(Booking b, DateTime now) {
    final cancelled =
        b.status == BookingStatus.cancelled || b.status == BookingStatus.expired;
    switch (_filter) {
      case _Filter.cancelled:
        return cancelled;
      case _Filter.today:
        return !cancelled && isSameDay(b.date, now);
      case _Filter.upcoming:
        return !cancelled && b.startAt.isAfter(now);
      case _Filter.past:
        return !cancelled && !b.endAt.isAfter(now);
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(ownerScheduleProvider);
    final now = ref.watch(nowProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add offline booking',
        onPressed: () => context.push(AppRoutes.ownerBookingNew),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                for (final f in _Filter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: Key('owner-filter-${f.name}'),
                      label: Text(_labels[f]!),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncValueView(
              value: schedule,
              onRetry: () => ref.invalidate(ownerScheduleProvider),
              data: (s) {
                final list = s.bookings.where((b) => _matches(b, now)).toList()
                  ..sort((a, b) => _filter == _Filter.upcoming || _filter == _Filter.today
                      ? a.startAt.compareTo(b.startAt)
                      : b.startAt.compareTo(a.startAt));
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.event_busy,
                    title: 'No ${_labels[_filter]!.toLowerCase()} bookings',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => BookingTile(
                    booking: list[i],
                    title: list[i].teamName,
                    showSource: true,
                    onTap: () => context.push(AppRoutes.ownerBooking(list[i].id)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
