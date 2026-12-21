import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/ground_addon.dart';
import '../../../providers/booking_draft_provider.dart';
import '../../../providers/booking_flow_providers.dart';

class AddonsScreen extends ConsumerWidget {
  const AddonsScreen({super.key, required this.groundId});

  final String groundId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(groundScheduleProvider(groundId));
    final draft = ref.watch(bookingDraftProvider);
    final theme = Theme.of(context);

    void next() => context.push(AppRoutes.groundCheckout(groundId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add-ons'),
        actions: [
          TextButton(
            key: const Key('addons-skip'),
            onPressed: () {
              for (final id in draft.addonQty.keys.toList()) {
                ref.read(bookingDraftProvider.notifier).setAddonQty(id, 0);
              }
              next();
            },
            child: const Text('Skip', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: AsyncValueView(
        value: schedule,
        onRetry: () => ref.invalidate(groundScheduleProvider(groundId)),
        data: (s) {
          final template =
              draft.sessionTemplateId == null ? null : s.templateById(draft.sessionTemplateId!);
          final date = draft.date;
          if (template == null || date == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pick a session first.'),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.go(AppRoutes.groundBook(groundId)),
                    child: const Text('Choose session'),
                  ),
                ],
              ),
            );
          }
          final sessionPrice = s.priceFor(template, date);
          var addonsTotal = 0;
          for (final a in s.addons) {
            addonsTotal += a.pricePaise * (draft.addonQty[a.id] ?? 0);
          }
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: ListTile(
                        title: Text('${template.name} · ${formatDay(date)}'),
                        subtitle: Text(template.timeLabel),
                        trailing: Text(formatPaise(sessionPrice),
                            style: theme.textTheme.titleMedium),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Need anything extra?', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (s.addons.isEmpty)
                      const Text('This ground has no add-ons. Continue to checkout.'),
                    for (final a in s.addons)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _AddonTile(
                          addon: a,
                          qty: draft.addonQty[a.id] ?? 0,
                          onChanged: (q) => ref
                              .read(bookingDraftProvider.notifier)
                              .setAddonQty(a.id, q),
                        ),
                      ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text('Session + add-ons', style: theme.textTheme.bodyMedium),
                          const Spacer(),
                          Text(formatPaise(sessionPrice + addonsTotal),
                              key: const Key('addons-total'),
                              style: theme.textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        key: const Key('addons-continue'),
                        onPressed: next,
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AddonTile extends StatelessWidget {
  const _AddonTile({required this.addon, required this.qty, required this.onChanged});

  final GroundAddon addon;
  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(addon.name, style: theme.textTheme.titleSmall),
                  Text('${formatPaise(addon.pricePaise)} each · max ${addon.maxQty}',
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(
              key: Key('addon-minus-${addon.id}'),
              onPressed: qty > 0 ? () => onChanged(qty - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 24,
              child: Text('$qty',
                  textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            ),
            IconButton(
              key: Key('addon-plus-${addon.id}'),
              onPressed: qty < addon.maxQty ? () => onChanged(qty + 1) : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
