import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/payout.dart';
import '../../../providers/data_providers.dart';
import '../../booking/widgets/booking_widgets.dart';

class OwnerPayoutsScreen extends ConsumerWidget {
  const OwnerPayoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ground = ref.watch(ownerGroundProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Payouts')),
      body: AsyncValueView(
        value: ground,
        onRetry: () => ref.invalidate(ownerGroundProvider),
        data: (g) => AsyncValueView(
          value: ref.watch(payoutsProvider(g.id)),
          onRetry: () => ref.invalidate(payoutsProvider(g.id)),
          data: (list) {
            if (list.isEmpty) {
              return const EmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'No payouts yet',
                message: 'Weekly payouts appear after your first completed bookings.',
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Paid weekly to your bank account for completed app bookings. '
                    'Offline bookings are not included because you already collected them.',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                for (final p in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PayoutCard(payout: p),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String payoutPeriod(Payout p) =>
    '${formatDay(p.periodStart)} – ${formatDay(p.periodEnd)}';

class _PayoutCard extends StatelessWidget {
  const _PayoutCard({required this.payout});
  final Payout payout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paid = payout.status == PayoutStatus.paid;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(AppRoutes.ownerPayout(payout.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                      child: Text(payoutPeriod(payout),
                          style: theme.textTheme.titleSmall)),
                  StatusChip(payout.status.label,
                      color: paid ? AppColors.green : AppColors.amber),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Figure('Gross', formatPaise(payout.grossPaise)),
                  _Figure('Commission', '− ${formatPaise(payout.commissionPaise)}'),
                  _Figure('Net', formatPaise(payout.netPaise), bold: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          Text(value,
              style: bold
                  ? theme.textTheme.titleMedium?.copyWith(color: AppColors.primary)
                  : theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class PayoutDetailScreen extends ConsumerWidget {
  const PayoutDetailScreen({super.key, required this.payoutId});

  final String payoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payout = ref.watch(payoutProvider(payoutId));
    return Scaffold(
      appBar: AppBar(title: const Text('Payout')),
      body: AsyncValueView(
        value: payout,
        onRetry: () => ref.invalidate(payoutProvider(payoutId)),
        data: (p) {
          final bookings = ref.watch(groundBookingsProvider(p.groundId));
          final theme = Theme.of(context);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(payoutPeriod(p), style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              StatusChip(
                p.status == PayoutStatus.paid
                    ? 'Paid on ${formatDate(p.paidOn!)}'
                    : 'Pending',
                color: p.status == PayoutStatus.paid ? AppColors.green : AppColors.amber,
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      PriceRow('Gross (session + add-ons)', p.grossPaise),
                      PriceRow('Commission', p.commissionPaise, negative: true),
                      const Divider(),
                      PriceRow('Net payout', p.netPaise, bold: true),
                    ],
                  ),
                ),
              ),
              SectionHeader('Bookings in this period (${p.bookingIds.length})'),
              AsyncValueView(
                value: bookings,
                onRetry: () => ref.invalidate(groundBookingsProvider(p.groundId)),
                data: (all) {
                  final list = all.where((b) => p.bookingIds.contains(b.id)).toList()
                    ..sort((a, b) => a.startAt.compareTo(b.startAt));
                  if (list.isEmpty) {
                    return const EmptyState(
                        icon: Icons.event_busy, title: 'No bookings in this period');
                  }
                  return Column(
                    children: [
                      for (final b in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              onTap: () => context.push(AppRoutes.ownerBooking(b.id)),
                              title: Text(b.teamName),
                              subtitle: Text('${formatDay(b.date)} · ${b.sessionName}'),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(formatPaise(b.ownerAmountPaise),
                                      style: theme.textTheme.titleSmall),
                                  Text('− ${formatPaise(b.commissionPaise)}',
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
