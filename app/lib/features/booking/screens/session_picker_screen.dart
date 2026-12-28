import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/config/business_config.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/ground.dart';
import '../../../data/models/session_template.dart';
import '../../../domain/availability.dart';
import '../../../providers/booking_draft_provider.dart';
import '../../../providers/booking_flow_providers.dart';
import '../../../providers/data_providers.dart';
import '../widgets/date_strip.dart';

class SessionPickerScreen extends ConsumerStatefulWidget {
  const SessionPickerScreen({super.key, required this.groundId});

  final String groundId;

  @override
  ConsumerState<SessionPickerScreen> createState() => _SessionPickerScreenState();
}

class _SessionPickerScreenState extends ConsumerState<SessionPickerScreen> {
  @override
  void initState() {
    super.initState();
    // Arriving without going through the ground page: start a fresh draft.
    Future.microtask(() {
      if (ref.read(bookingDraftProvider).groundId != widget.groundId) {
        ref.read(bookingDraftProvider.notifier).start(widget.groundId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(groundScheduleProvider(widget.groundId));
    final draft = ref.watch(bookingDraftProvider);
    final now = ref.watch(nowProvider);
    final today = dateOnly(now);
    final dates = [
      for (var i = 0; i < BusinessConfig.bookingWindowDays; i++)
        today.add(Duration(days: i)),
    ];
    final selectedDate = draft.date ?? today;

    return Scaffold(
      appBar: AppBar(title: const Text('Pick a session')),
      body: AsyncValueView(
        value: schedule,
        onRetry: () => ref.invalidate(groundScheduleProvider(widget.groundId)),
        data: (s) {
          final allowed = s.ground.ballTypesAllowed.toList();
          final ball = draft.ballType ??
              (allowed.contains(BallType.leather) ? BallType.leather : allowed.first);
          final sessions = s
              .sortedTemplates
              .map((t) => (t, s.slot(t, selectedDate, now)))
              .where((e) => e.$2.status != SlotStatus.notOffered)
              .toList();
          final selectedAvailable = draft.sessionTemplateId != null &&
              sessions.any((e) =>
                  e.$1.id == draft.sessionTemplateId && e.$2.isAvailable);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(s.ground.name,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
              DateStrip(
                dates: dates,
                selected: selectedDate,
                onSelected: (d) =>
                    ref.read(bookingDraftProvider.notifier).selectDate(d),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(formatDay(selectedDate),
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    if (sessions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('No sessions offered on this day.')),
                      ),
                    for (final e in sessions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SessionCard(
                          template: e.$1,
                          slot: e.$2,
                          pricePaise: s.priceFor(e.$1, selectedDate),
                          selected: draft.sessionTemplateId == e.$1.id,
                          onTap: () => ref
                              .read(bookingDraftProvider.notifier)
                              .selectSession(e.$1.id, selectedDate),
                        ),
                      ),
                    if (allowed.length > 1) ...[
                      const SizedBox(height: 8),
                      Text('Ball type',
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 8),
                      SegmentedButton<BallType>(
                        segments: [
                          for (final b in allowed)
                            ButtonSegment(value: b, label: Text('${b.label} ball')),
                        ],
                        selected: {ball},
                        onSelectionChanged: (v) => ref
                            .read(bookingDraftProvider.notifier)
                            .selectBall(v.first),
                      ),
                    ],
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    key: const Key('session-continue'),
                    onPressed: selectedAvailable
                        ? () {
                            ref.read(bookingDraftProvider.notifier).selectBall(ball);
                            context.push(AppRoutes.groundAddons(widget.groundId));
                          }
                        : null,
                    child: const Text('Continue'),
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

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.template,
    required this.slot,
    required this.pricePaise,
    required this.selected,
    required this.onTap,
  });

  final SessionTemplate template;
  final SlotAvailability slot;
  final int pricePaise;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final available = slot.isAvailable;
    final label = switch (slot.status) {
      SlotStatus.booked => 'Booked',
      SlotStatus.blocked => 'Unavailable',
      SlotStatus.past => 'Started',
      _ => '',
    };
    final color = available ? AppColors.green : AppColors.grey;
    return Opacity(
      opacity: available ? 1 : 0.65,
      child: Card(
        key: Key('session-${template.name}'),
        color: selected ? AppColors.green.withValues(alpha: 0.10) : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? AppColors.green : color.withValues(alpha: 0.5),
              width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: available ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  template.name == 'Evening'
                      ? Icons.nights_stay_outlined
                      : template.name == 'Full day'
                          ? Icons.wb_twilight
                          : Icons.wb_sunny_outlined,
                  color: color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(template.name, style: theme.textTheme.titleMedium),
                      Text(template.timeLabel, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                if (available)
                  Text(formatPaise(pricePaise),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: AppColors.green))
                else
                  Text(label, style: theme.textTheme.titleSmall),
                if (selected) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.check_circle, color: AppColors.green),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
