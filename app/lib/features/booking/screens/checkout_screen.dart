import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/config/business_config.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/team.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../domain/pricing.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/booking_draft_provider.dart';
import '../../../providers/booking_flow_providers.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';
import '../widgets/booking_widgets.dart';
import '../widgets/payment_sheet.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.groundId});

  final String groundId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String? _error;
  String? _confirmedId;

  Future<String?> _processPayment(
    GroundSchedule s,
    Team team,
    PaymentMode method,
    bool simulateFailure,
  ) async {
    final draft = ref.read(bookingDraftProvider);
    final notifier = ref.read(bookingDraftProvider.notifier);
    final actions = ref.read(appActionsProvider);
    final user = ref.read(sessionProvider).user!;
    notifier
      ..selectPayment(method)
      ..setSimulateFailure(simulateFailure);
    try {
      var id = draft.pendingBookingId;
      if (id == null) {
        final addons = <BookingAddon>[
          for (final a in s.addons)
            if ((draft.addonQty[a.id] ?? 0) > 0)
              BookingAddon(
                addonId: a.id,
                name: a.name,
                qty: draft.addonQty[a.id]!,
                unitPricePaise: a.pricePaise,
              ),
        ];
        final created = await actions.createPendingBooking(NewBookingRequest(
          groundId: widget.groundId,
          sessionTemplateId: draft.sessionTemplateId!,
          date: draft.date!,
          ballType: draft.ballType ?? s.ground.ballTypesAllowed.first,
          addons: addons,
          teamId: team.id,
          teamName: team.name,
          userId: user.id,
          contactPhone: user.phone,
        ));
        id = created.id;
        notifier.setPending(id);
      }
      final confirmed = await actions.confirmPayment(
        id,
        method: method,
        simulateFailure: simulateFailure,
      );
      _confirmedId = confirmed.id;
      return null;
    } on PaymentFailedException catch (e) {
      return e.message;
    } on SlotUnavailableException catch (e) {
      notifier.clearPending();
      return e.message;
    }
  }

  Future<void> _openPayment(GroundSchedule s, Team team, int totalPaise) async {
    final draft = ref.read(bookingDraftProvider);
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: true,
      builder: (_) => PaymentSheet(
        totalPaise: totalPaise,
        initialMethod: draft.paymentMethod,
        initialSimulateFailure: draft.simulateFailure,
        onPay: (method, fail) => _processPayment(s, team, method, fail),
      ),
    );
    if (!mounted) return;
    if (result == true && _confirmedId != null) {
      final id = _confirmedId!;
      setState(() => _error = null);
      context.go(AppRoutes.bookingConfirmed(id));
      Future.microtask(() => ref.read(bookingDraftProvider.notifier).reset());
    } else if (result is String) {
      setState(() => _error = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(groundScheduleProvider(widget.groundId));
    final teams = ref.watch(myTeamsProvider);
    final draft = ref.watch(bookingDraftProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: AsyncValueView(
        value: schedule,
        onRetry: () => ref.invalidate(groundScheduleProvider(widget.groundId)),
        data: (s) => AsyncValueView(
          value: teams,
          onRetry: () => ref.invalidate(myTeamsProvider),
          data: (teamList) {
            final template = draft.sessionTemplateId == null
                ? null
                : s.templateById(draft.sessionTemplateId!);
            final date = draft.date;
            if (template == null || date == null) {
              return EmptyState(
                icon: Icons.event_busy,
                title: 'No session selected',
                actionLabel: 'Choose session',
                onAction: () => context.go(AppRoutes.groundBook(widget.groundId)),
              );
            }
            if (teamList.isEmpty) {
              return EmptyState(
                icon: Icons.groups_outlined,
                title: 'Create a team first',
                message: 'Bookings are made for a team.',
                actionLabel: 'Create team',
                onAction: () => context.go(AppRoutes.teamNew),
              );
            }
            final team = teamList.firstWhere(
              (t) => t.id == draft.teamId,
              orElse: () => teamList.first,
            );
            final addons = <BookingAddon>[
              for (final a in s.addons)
                if ((draft.addonQty[a.id] ?? 0) > 0)
                  BookingAddon(
                    addonId: a.id,
                    name: a.name,
                    qty: draft.addonQty[a.id]!,
                    unitPricePaise: a.pricePaise,
                  ),
            ];
            final price = priceBooking(
              sessionPaise: s.priceFor(template, date),
              addons: addons,
              source: BookingSource.app,
            );

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_error != null)
                        Container(
                          key: const Key('payment-error'),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.red),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: AppColors.red),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_error!)),
                            ],
                          ),
                        ),
                      Text('Team', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final t in teamList)
                            ChoiceChip(
                              key: Key('team-chip-${t.id}'),
                              label: Text(t.name),
                              selected: t.id == team.id,
                              onSelected: (_) =>
                                  ref.read(bookingDraftProvider.notifier).selectTeam(t.id),
                            ),
                        ],
                      ),
                      const SectionHeader('Summary'),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InfoRow('Ground', s.ground.name),
                              InfoRow('Date', formatDay(date)),
                              InfoRow('Session', '${template.name} · ${template.timeLabel}'),
                              InfoRow('Ball', '${(draft.ballType ?? s.ground.ballTypesAllowed.first).label} ball'),
                              if (addons.isNotEmpty)
                                InfoRow('Add-ons',
                                    addons.map((a) => '${a.name} × ${a.qty}').join(', ')),
                            ],
                          ),
                        ),
                      ),
                      const SectionHeader('Price'),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              PriceRow('Session', price.sessionPaise),
                              PriceRow('Add-ons', price.addonsPaise),
                              PriceRow('Platform fee', price.feePaise),
                              const Divider(),
                              PriceRow('Total', price.totalPaise, bold: true),
                            ],
                          ),
                        ),
                      ),
                      const SectionHeader('Cancellation policy'),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            '• More than ${BusinessConfig.fullRefundHours} h before start: 100% refund\n'
                            '• ${BusinessConfig.partialRefundHours}–${BusinessConfig.fullRefundHours} h: ${BusinessConfig.partialRefundPercent}% refund\n'
                            '• Under ${BusinessConfig.partialRefundHours} h: no refund\n'
                            'The platform fee is not refunded.',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                      key: const Key('checkout-pay'),
                      onPressed: () => _openPayment(s, team, price.totalPaise),
                      child: Text(_error == null ? 'Pay now' : 'Retry payment'),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
