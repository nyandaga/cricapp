import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/session_template.dart';
import '../../../domain/owner_stats.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/booking_flow_providers.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/owner_providers.dart';
import '../../booking/widgets/date_strip.dart';
import '../widgets/owner_widgets.dart';

class OwnerCalendarScreen extends ConsumerStatefulWidget {
  const OwnerCalendarScreen({super.key});

  @override
  ConsumerState<OwnerCalendarScreen> createState() => _State();
}

class _State extends ConsumerState<OwnerCalendarScreen> {
  DateTime? _selected;
  DateTime? _weekStart;

  Future<void> _onFree(GroundSchedule s, SessionTemplate template, DateTime date) async {
    final action = await showModalBottomSheet<SlotAction>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SlotActionSheet(
        title: '${template.name} · ${formatDay(date)}',
        subtitle: template.timeLabel,
      ),
    );
    if (!mounted || action == null) return;
    if (action.choice == 'offline') {
      final d = '${date.year}-${date.month}-${date.day}';
      context.push('${AppRoutes.ownerBookingNew}?date=$d&session=${template.id}');
      return;
    }
    final wholeDay = action.choice == 'day';
    await ref.read(appActionsProvider).blockSession(
          groundId: s.ground.id,
          date: date,
          reason: action.reason,
          sessionTemplateId: wholeDay ? null : template.id,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(wholeDay
            ? 'Whole day blocked'
            : '${template.name} blocked. Players can no longer book it.')));
  }

  Future<void> _onBlocked(OwnerSlot slot, String name, DateTime date) async {
    final block = slot.block!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unblock this session?'),
        content: Text(
            '${block.isWholeDay ? 'The whole day' : name} on ${formatDay(date)} is blocked: '
            '"${block.reason}". Players will be able to book it again.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Keep blocked')),
          TextButton(
              key: const Key('confirm-unblock'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Unblock')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(appActionsProvider).unblockSession(block.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unblocked')));
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(ownerScheduleProvider);
    final now = ref.watch(nowProvider);
    final today = dateOnly(now);
    final weekStart = _weekStart ?? weekStartOf(today);
    final selected = _selected ?? today;
    final week = [for (var i = 0; i < 7; i++) weekStart.add(Duration(days: i))];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: AsyncValueView(
        value: schedule,
        onRetry: () => ref.invalidate(ownerScheduleProvider),
        data: (s) {
          final rows = s.sortedTemplates
              .map((t) => (
                    t,
                    ownerSlot(
                      template: t,
                      date: selected,
                      now: now,
                      templates: s.templates,
                      bookings: s.bookings,
                      blocks: s.blocks,
                    )
                  ))
              .toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      key: const Key('prev-week'),
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => setState(() {
                        _weekStart = weekStart.subtract(const Duration(days: 7));
                        _selected = _weekStart;
                      }),
                    ),
                    Expanded(
                      child: Text(
                        '${formatDay(week.first)} – ${formatDay(week.last)}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      key: const Key('next-week'),
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => setState(() {
                        _weekStart = weekStart.add(const Duration(days: 7));
                        _selected = _weekStart;
                      }),
                    ),
                  ],
                ),
              ),
              DateStrip(
                dates: week,
                selected: selected,
                onSelected: (d) => setState(() => _selected = d),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Align(alignment: Alignment.centerLeft, child: SlotLegend()),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(formatDay(selected), style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final e in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _SlotCard(
                          key: Key('cal-${e.$1.name}'),
                          name: e.$1.name,
                          time: e.$1.timeLabel,
                          slot: e.$2,
                          onTap: () {
                            final slot = e.$2;
                            switch (slot.state) {
                              case OwnerSlotState.free:
                                _onFree(s, e.$1, selected);
                              case OwnerSlotState.blocked:
                                _onBlocked(slot, e.$1.name, selected);
                              case OwnerSlotState.booked:
                                context.push(AppRoutes.ownerBooking(slot.booking!.id));
                              case OwnerSlotState.pastFree:
                                break;
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    super.key,
    required this.name,
    required this.time,
    required this.slot,
    required this.onTap,
  });

  final String name;
  final String time;
  final OwnerSlot slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = ownerSlotColor(slot.state);
    final b = slot.booking;
    final subtitle = b != null
        ? '${b.teamName} · ${formatPaise(b.totalPaise)}'
        : slot.block != null
            ? 'Blocked: ${slot.block!.reason}'
            : slot.state == OwnerSlotState.free
                ? 'Tap to block or add an offline booking'
                : 'Session has passed';
    return Opacity(
      opacity: slot.state == OwnerSlotState.pastFree ? 0.5 : 1,
      child: Card(
        color: color.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.6)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: theme.textTheme.titleMedium),
                      Text(time, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(subtitle, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                StatusChip(ownerSlotLabel(slot.state), color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
