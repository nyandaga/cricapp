import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/rating_stars.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../domain/refund.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/repository_providers.dart';
import '../../../providers/session_provider.dart';
import '../widgets/booking_widgets.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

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

  Future<void> _cancel(Booking b) async {
    final now = ref.read(clockProvider)();
    final refund = refundForPlayerCancellation(
      sessionPaise: b.sessionPricePaise,
      addonsPaise: b.addonsPaise,
      startAt: b.startAt,
      now: now,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${b.groundName}\n${formatDay(b.date)} · ${b.sessionName}'),
            const SizedBox(height: 16),
            Container(
              key: const Key('refund-preview'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (refund.refundPaise > 0 ? AppColors.green : AppColors.red)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                refund.refundPaise > 0
                    ? 'You will be refunded ${formatPaise(refund.refundPaise)} '
                        '(${refund.percent}% of session and add-ons).'
                    : 'No refund: this is less than 24 hours before the start.',
              ),
            ),
            const SizedBox(height: 8),
            Text('The platform fee (${formatPaise(b.convenienceFeePaise)}) is not refunded.',
                style: Theme.of(ctx).textTheme.bodySmall),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep booking'),
          ),
          TextButton(
            key: const Key('confirm-cancel'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final result = await ref.read(appActionsProvider).cancelBooking(b.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result.refundPaise > 0
            ? 'Booking cancelled. ${formatPaise(result.refundPaise)} will be refunded.'
            : 'Booking cancelled.'),
      ));
    } on RuleViolationException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final now = ref.watch(nowProvider);
    final theme = Theme.of(context);
    final review = ref.watch(reviewForBookingProvider(b.id)).asData?.value;
    final canCancel = b.blocksSession && b.startAt.isAfter(now);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(b.groundName, style: theme.textTheme.headlineSmall),
            ),
            BookingStatusChip(b.status),
          ],
        ),
        const SizedBox(height: 4),
        Text('Booking ID  ${b.id}', style: theme.textTheme.bodySmall),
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
                InfoRow('Team', b.teamName),
                InfoRow('Ball', '${b.ballType.label} ball'),
                if (b.addons.isNotEmpty)
                  InfoRow('Add-ons',
                      b.addons.map((a) => '${a.name} × ${a.qty}').join(', ')),
                if (b.status == BookingStatus.confirmed ||
                    b.status == BookingStatus.pendingPayment)
                  InfoRow('Starts', relativeDay(b.date, now)),
              ],
            ),
          ),
        ),
        const SectionHeader('Payment'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                PriceRow('Session', b.sessionPricePaise),
                PriceRow('Add-ons', b.addonsPaise),
                PriceRow('Platform fee', b.convenienceFeePaise),
                const Divider(),
                PriceRow('Total', b.totalPaise, bold: true),
                if (b.status == BookingStatus.cancelled)
                  PriceRow('Refund', b.refundPaise, note: 'Platform fee is not refunded'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => context.go(AppRoutes.ground(b.groundId)),
          icon: const Icon(Icons.stadium_outlined),
          label: const Text('View ground'),
        ),
        if (b.teamId != null && b.status == BookingStatus.confirmed)
          _BookingMatch(booking: b),
        if (canCancel) ...[
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('cancel-booking'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: _busy ? null : () => _cancel(b),
            child: const Text('Cancel booking'),
          ),
        ],
        if (b.status == BookingStatus.completed) ...[
          const SectionHeader('Your review'),
          if (review == null)
            FilledButton.icon(
              key: const Key('rate-ground'),
              onPressed: () => context.push(AppRoutes.bookingReview(b.id)),
              icon: const Icon(Icons.star_rounded),
              label: const Text('Rate ground'),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RatingStars(rating: review.rating.toDouble(), showValue: false, size: 22),
                    const SizedBox(height: 8),
                    Text(review.comment.isEmpty ? 'No comment' : review.comment),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Lets a captain turn this booking into a team match.
class _BookingMatch extends ConsumerWidget {
  const _BookingMatch({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamId = booking.teamId!;
    final team = ref.watch(teamProvider(teamId)).asData?.value;
    final fixtures = ref.watch(fixturesProvider(teamId)).asData?.value;
    if (team == null || fixtures == null) return const SizedBox.shrink();
    final existing =
        fixtures.where((f) => f.bookingId == booking.id).firstOrNull;
    final userId = ref.watch(sessionProvider).user?.id;
    if (existing == null && !team.canManage(userId)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: OutlinedButton.icon(
        key: const Key('booking-match'),
        onPressed: () => context.go(existing == null
            ? AppRoutes.matchNew(teamId, bookingId: booking.id)
            : AppRoutes.match(teamId, existing.id)),
        icon: const Icon(Icons.sports_cricket_outlined),
        label: Text(
            existing == null ? 'Add match for this booking' : 'View match'),
      ),
    );
  }
}
