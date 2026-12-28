import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../domain/owner_stats.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../booking/widgets/booking_widgets.dart';

class OwnerBookingDetailScreen extends ConsumerWidget {
  const OwnerBookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingProvider(bookingId));
    return Scaffold(
      appBar: AppBar(title: const Text('Booking')),
      body: AsyncValueView(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(bookingId)),
        data: (b) => _Body(booking: b),
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.booking});
  final Booking booking;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _busy = false;

  Future<void> _run(Future<Object?> Function() action, String message) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } on RuleViolationException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(Booking b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${b.teamName}\n${formatDay(b.date)} · ${b.sessionName}'),
            const SizedBox(height: 12),
            Container(
              key: const Key('owner-refund-preview'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                b.source == BookingSource.app
                    ? 'Full refund of ${formatPaise(b.totalPaise)} to the team, '
                        'including the ${formatPaise(b.convenienceFeePaise)} platform fee. '
                        'You will not earn from this booking.'
                    : 'The session will be freed. Return ${formatPaise(b.totalPaise)} '
                        'to the team yourself.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Keep booking')),
          TextButton(
              key: const Key('owner-confirm-cancel'),
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: const Text('Cancel booking')),
        ],
      ),
    );
    if (ok != true) return;
    await _run(
      () => ref.read(appActionsProvider).cancelBooking(b.id, byOwner: true),
      'Booking cancelled. The team is refunded in full.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final now = ref.watch(nowProvider);
    final theme = Theme.of(context);
    final confirmed = b.status == BookingStatus.confirmed;
    final started = !b.startAt.isAfter(now);
    final isApp = b.source == BookingSource.app;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: Text(b.teamName, style: theme.textTheme.headlineSmall)),
            BookingStatusChip(b.status),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            Text('Booking ID  ${b.id}', style: theme.textTheme.bodySmall),
            StatusChip(b.source.label,
                color: isApp ? AppColors.primary : theme.colorScheme.outline),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow('Date', formatDay(b.date)),
                InfoRow('Session',
                    '${b.sessionName} · ${formatMinutes(b.startAt.hour * 60 + b.startAt.minute)} – ${formatMinutes(b.endAt.hour * 60 + b.endAt.minute)}'),
                InfoRow('Ball', '${b.ballType.label} ball'),
                InfoRow(
                  'Contact',
                  confirmed ? '+91 ${b.contactPhone}' : '+91 ${maskPhone(b.contactPhone)}',
                ),
                if (!confirmed)
                  Padding(
                    padding: const EdgeInsets.only(left: 110),
                    child: Text('Shown only for confirmed bookings',
                        style: theme.textTheme.bodySmall),
                  ),
                if (b.addons.isNotEmpty)
                  InfoRow('Add-ons',
                      b.addons.map((a) => '${a.name} × ${a.qty}').join(', ')),
              ],
            ),
          ),
        ),
        const SectionHeader('Amounts'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                PriceRow('Session', b.sessionPricePaise),
                if (b.addonsPaise > 0) PriceRow('Add-ons', b.addonsPaise),
                if (isApp) ...[
                  PriceRow('Platform fee (paid by team)', b.convenienceFeePaise),
                  PriceRow('Team paid', b.totalPaise),
                  const Divider(),
                  PriceRow('Commission', b.commissionPaise, negative: true),
                  PriceRow('You earn', b.ownerAmountPaise, bold: true),
                ] else ...[
                  const Divider(),
                  PriceRow('Collected (${b.paymentMode?.label ?? 'cash'})',
                      b.amountCollectedPaise ?? b.totalPaise),
                  PriceRow('Commission (offline)', 0),
                  PriceRow('You keep', b.ownerAmountPaise, bold: true),
                ],
                if (b.status == BookingStatus.cancelled)
                  PriceRow('Refunded to team', b.refundPaise),
              ],
            ),
          ),
        ),
        if (confirmed && started) ...[
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('mark-completed'),
            onPressed: _busy
                ? null
                : () => _run(() => ref.read(appActionsProvider).markCompleted(b.id),
                    'Marked as completed'),
            child: const Text('Mark completed'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const Key('mark-no-show'),
            onPressed: _busy
                ? null
                : () => _run(() => ref.read(appActionsProvider).markNoShow(b.id),
                    'Marked as no-show'),
            child: const Text('Mark no-show'),
          ),
        ],
        if (confirmed && !started) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            key: const Key('owner-cancel-booking'),
            onPressed: _busy ? null : () => _cancel(b),
            style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red,
                side: const BorderSide(color: AppColors.red)),
            child: const Text('Cancel booking'),
          ),
        ],
      ],
    );
  }
}
