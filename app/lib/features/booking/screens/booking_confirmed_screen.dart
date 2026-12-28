import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../providers/data_providers.dart';
import '../widgets/booking_widgets.dart';

class BookingConfirmedScreen extends ConsumerWidget {
  const BookingConfirmedScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingProvider(bookingId));
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Booking confirmed'),
          automaticallyImplyLeading: false,
        ),
        body: AsyncValueView(
          value: booking,
          onRetry: () => ref.invalidate(bookingProvider(bookingId)),
          data: (b) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                      color: AppColors.green, shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 64, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              Text("You're booked!",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('Booking ID  ${b.id}',
                  key: const Key('confirmed-booking-id'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: AppColors.primary)),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoRow('Ground', b.groundName),
                      InfoRow('Date', formatDay(b.date)),
                      InfoRow('Session', '${b.sessionName} · ${formatMinutes(b.startAt.hour * 60 + b.startAt.minute)}'),
                      InfoRow('Team', b.teamName),
                      InfoRow('Paid', formatPaise(b.totalPaise)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('Coming soon'))),
                      icon: const Icon(Icons.calendar_month),
                      label: const Text('Add to calendar'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Coming soon'))),
                icon: const Icon(Icons.share),
                label: const Text('Share on WhatsApp'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('view-booking'),
                onPressed: () => context.go(AppRoutes.booking(b.id)),
                child: const Text('View booking'),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const Key('confirmed-done'),
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
