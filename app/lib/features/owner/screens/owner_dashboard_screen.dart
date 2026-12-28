import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/booking.dart';
import '../../../domain/owner_stats.dart';
import '../../../providers/booking_flow_providers.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/owner_providers.dart';
import '../widgets/owner_widgets.dart';

class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(ownerScheduleProvider);
    final now = ref.watch(nowProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-offline-booking'),
        onPressed: () => context.push(AppRoutes.ownerBookingNew),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add offline booking'),
      ),
      body: AsyncValueView(
        value: schedule,
        onRetry: () => ref.invalidate(ownerScheduleProvider),
        data: (s) => _Body(schedule: s, now: now),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.schedule, required this.now});

  final GroundSchedule schedule;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = dateOnly(now);
    final weekStart = weekStartOf(today);
    final weekEnd = weekStart.add(const Duration(days: 6));
    final weekBookings = schedule.bookings
        .where((b) =>
            isEarning(b) && !b.date.isBefore(weekStart) && !b.date.isAfter(weekEnd))
        .toList();
    final revenue = weekBookings.fold<int>(0, (a, b) => a + b.ownerAmountPaise);
    final occupancy = weeklyOccupancy(
      templates: schedule.templates,
      bookings: schedule.bookings,
      blocks: schedule.blocks,
      weekStart: weekStart,
    );
    final alerts = schedule.bookings
        .where((b) =>
            b.source == BookingSource.app &&
            b.status == BookingStatus.confirmed &&
            b.startAt.isAfter(now))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final sessions = schedule.sortedTemplates
        .where((t) => t.dayTypes.isNotEmpty)
        .map((t) => (
              t,
              ownerSlot(
                template: t,
                date: today,
                now: now,
                templates: schedule.templates,
                bookings: schedule.bookings,
                blocks: schedule.blocks,
              )
            ))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text(schedule.ground.name, style: theme.textTheme.headlineSmall),
        Text(formatDay(today), style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: KpiTile(
                  key: const Key('kpi-bookings'),
                  label: 'Bookings this week',
                  value: '${weekBookings.length}',
                  icon: Icons.event_available),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiTile(
                  key: const Key('kpi-revenue'),
                  label: 'Net revenue',
                  value: formatPaise(revenue),
                  icon: Icons.currency_rupee),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: KpiTile(
                  key: const Key('kpi-occupancy'),
                  label: 'Occupancy',
                  value: '${occupancy.percent}%',
                  icon: Icons.pie_chart_outline),
            ),
          ],
        ),
        const SectionHeader("Today's sessions"),
        for (final e in sessions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TodayRow(template: e.$1.name, time: e.$1.timeLabel, slot: e.$2),
          ),
        SectionHeader('New booking alerts',
            actionLabel: 'All bookings',
            onAction: () => context.go(AppRoutes.ownerBookings)),
        if (alerts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No new bookings yet.'),
            ),
          ),
        for (final b in alerts.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _AlertCard(booking: b, now: now),
          ),
      ],
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.template, required this.time, required this.slot});

  final String template;
  final String time;
  final OwnerSlot slot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = ownerSlotColor(slot.state);
    final b = slot.booking;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: b == null ? null : () => context.push(AppRoutes.ownerBooking(b.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 40,
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$template · $time', style: theme.textTheme.titleSmall),
                    Text(
                      b != null
                          ? b.teamName
                          : slot.block != null
                              ? 'Blocked: ${slot.block!.reason}'
                              : slot.state == OwnerSlotState.pastFree
                                  ? 'No booking'
                                  : 'Free',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (b != null)
                BookingStatusChip(b.status)
              else
                StatusChip(ownerSlotLabel(slot.state), color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.booking, required this.now});

  final Booking booking;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNew = now.difference(booking.createdAt).inHours < 24;
    return Card(
      color: isNew ? AppColors.red.withValues(alpha: 0.06) : null,
      child: ListTile(
        onTap: () => context.push(AppRoutes.ownerBooking(booking.id)),
        leading: CircleAvatar(
          backgroundColor: AppColors.red.withValues(alpha: 0.12),
          child: const Icon(Icons.notifications_active_outlined, color: AppColors.red),
        ),
        title: Text('${booking.teamName} booked ${booking.sessionName}'),
        subtitle: Text('${formatDay(booking.date)} · ${formatPaise(booking.ownerAmountPaise)} to you'),
        trailing: isNew
            ? const StatusChip('NEW', color: AppColors.red)
            : Text(relativeDay(booking.date, now), style: theme.textTheme.bodySmall),
      ),
    );
  }
}
