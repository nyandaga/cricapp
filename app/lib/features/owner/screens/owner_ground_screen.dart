import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_placeholder_image.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/ground.dart';
import '../../../data/models/ground_addon.dart';
import '../../../data/models/pricing_rule.dart';
import '../../../data/models/session_template.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/booking_draft_provider.dart';
import '../../../providers/booking_flow_providers.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/owner_providers.dart';
import '../../../providers/repository_providers.dart';
import '../../../providers/session_provider.dart';
import '../widgets/owner_widgets.dart';

class OwnerGroundScreen extends ConsumerWidget {
  const OwnerGroundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(ownerScheduleProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My ground')),
      body: AsyncValueView(
        value: schedule,
        onRetry: () => ref.invalidate(ownerScheduleProvider),
        data: (s) => _Body(schedule: s),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.schedule});

  final GroundSchedule schedule;

  void _toast(BuildContext context, String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    final g = schedule.ground;
    final name = await showTextSheet(context,
        title: 'Ground name', initial: g.name, label: 'Name');
    if (name == null || !context.mounted) return;
    await ref.read(appActionsProvider).updateGround(g.copyWith(name: name));
    if (context.mounted) _toast(context, 'Ground name updated');
  }

  Future<void> _editDescription(BuildContext context, WidgetRef ref) async {
    final g = schedule.ground;
    final text = await showTextSheet(context,
        title: 'Description', initial: g.description, maxLines: 5, label: 'Description');
    if (text == null || !context.mounted) return;
    await ref.read(appActionsProvider).updateGround(g.copyWith(description: text));
    if (context.mounted) _toast(context, 'Description updated');
  }

  Future<void> _editPolicy(BuildContext context, WidgetRef ref) async {
    final g = schedule.ground;
    final text = await showTextSheet(context,
        title: 'Cancellation policy',
        initial: g.cancellationPolicy,
        maxLines: 6,
        label: 'Policy shown to players');
    if (text == null || !context.mounted) return;
    await ref.read(appActionsProvider).updateGround(g.copyWith(cancellationPolicy: text));
    if (context.mounted) _toast(context, 'Cancellation policy updated');
  }

  Future<void> _editPrice(
      BuildContext context, WidgetRef ref, SessionTemplate t, DayType type) async {
    final current = schedule.rules
        .firstWhere((r) => r.sessionTemplateId == t.id && r.dayType == type)
        .pricePaise;
    final value = await showAmountSheet(
      context,
      title: '${t.name} · ${type.label} price',
      hint: t.timeLabel,
      initialRupees: current ~/ 100,
    );
    if (value == null || !context.mounted) return;
    await ref.read(appActionsProvider).updatePrice(t.id, type, rupees(value));
    if (context.mounted) _toast(context, 'Price updated to ${formatPaise(rupees(value))}');
  }

  Future<void> _editAddon(BuildContext context, WidgetRef ref, GroundAddon a) async {
    final value = await showAmountSheet(
      context,
      title: '${a.name} price',
      initialRupees: a.pricePaise ~/ 100,
    );
    if (value == null || !context.mounted) return;
    await ref.read(appActionsProvider).updateAddon(a.copyWith(pricePaise: rupees(value)));
    if (context.mounted) _toast(context, '${a.name} price updated');
  }

  Future<void> _blockRange(BuildContext context, WidgetRef ref) async {
    final now = ref.read(clockProvider)();
    final today = dateOnly(now);
    final range = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
      helpText: 'Block dates',
    );
    if (range == null || !context.mounted) return;
    final reason = await showTextSheet(context,
        title: 'Reason', initial: 'Pitch maintenance', label: 'Reason');
    if (reason == null || !context.mounted) return;

    var blocked = 0;
    var skipped = 0;
    for (var d = dateOnly(range.start);
        !d.isAfter(range.end);
        d = d.add(const Duration(days: 1))) {
      final hasBooking = schedule.bookings.any((b) => b.blocksSession && isSameDay(b.date, d));
      final already =
          schedule.blocks.any((b) => b.isWholeDay && isSameDay(b.date, d));
      if (hasBooking) {
        skipped++;
        continue;
      }
      if (already) continue;
      await ref.read(appActionsProvider).blockSession(
            groundId: schedule.ground.id,
            date: d,
            reason: reason,
          );
      blocked++;
    }
    if (context.mounted) {
      _toast(
          context,
          '$blocked day(s) blocked'
          '${skipped > 0 ? ', $skipped skipped because they already have bookings' : ''}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = schedule.ground;
    final theme = Theme.of(context);
    final now = ref.watch(nowProvider);
    final areas = ref.watch(areasProvider).asData?.value ?? const [];
    final areaName =
        areas.where((a) => a.id == g.areaId).map((a) => a.name).firstOrNull ?? '';
    final upcomingBlocks = schedule.blocks
        .where((b) => !b.date.isBefore(dateOnly(now)))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppPlaceholderImage(name: g.name, height: 120),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: Text(g.name, style: theme.textTheme.headlineSmall)),
            IconButton(
              key: const Key('edit-ground-name'),
              tooltip: 'Edit name',
              onPressed: () => _editProfile(context, ref),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        Text('$areaName · ${g.address}', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        Text('${g.pitchType.label} · ${g.sizeCategory.label} · '
            '${g.ballTypesAllowed.map((b) => b.label).join(' + ')} ball',
            style: theme.textTheme.bodySmall),
        SectionHeader('Description',
            actionLabel: 'Edit', onAction: () => _editDescription(context, ref)),
        Text(g.description),
        const SectionHeader('Amenities'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final a in Amenity.values)
              FilterChip(
                key: Key('amenity-${a.name}'),
                label: Text(a.label),
                selected: g.amenities.contains(a),
                onSelected: (on) {
                  final set = {...g.amenities};
                  on ? set.add(a) : set.remove(a);
                  ref.read(appActionsProvider).updateGround(g.copyWith(amenities: set));
                },
              ),
          ],
        ),
        const SectionHeader('Sessions and prices'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final t in schedule.sortedTemplates)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.name, style: theme.textTheme.titleSmall),
                              Text(t.timeLabel, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        for (final type in DayType.values)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: OutlinedButton(
                              key: Key('price-${t.name}-${type.name}'),
                              onPressed: () => _editPrice(context, ref, t, type),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(type.label, style: const TextStyle(fontSize: 10)),
                                  Text(
                                    formatPaise(schedule.rules
                                        .firstWhere((r) =>
                                            r.sessionTemplateId == t.id &&
                                            r.dayType == type)
                                        .pricePaise),
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SectionHeader('Add-ons'),
        Card(
          child: Column(
            children: [
              for (final a in schedule.addons)
                ListTile(
                  key: Key('addon-${a.id}'),
                  title: Text(a.name),
                  subtitle: Text('Up to ${a.maxQty} per booking'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(formatPaise(a.pricePaise),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      const Icon(Icons.edit_outlined, size: 18),
                    ],
                  ),
                  onTap: () => _editAddon(context, ref, a),
                ),
            ],
          ),
        ),
        SectionHeader('Cancellation policy',
            actionLabel: 'Edit', onAction: () => _editPolicy(context, ref)),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(g.cancellationPolicy),
          ),
        ),
        SectionHeader('Blocked dates',
            actionLabel: 'Block dates', onAction: () => _blockRange(context, ref)),
        if (upcomingBlocks.isEmpty)
          const Text('No upcoming blocked sessions.')
        else
          Card(
            child: Column(
              children: [
                for (final b in upcomingBlocks)
                  ListTile(
                    title: Text(formatDay(b.date)),
                    subtitle: Text(
                      '${b.isWholeDay ? 'Whole day' : schedule.templateById(b.sessionTemplateId!)?.name ?? 'Session'}'
                      ' · ${b.reason}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Unblock',
                      icon: const Icon(Icons.lock_open),
                      onPressed: () async {
                        await ref.read(appActionsProvider).unblockSession(b.id);
                        if (context.mounted) _toast(context, 'Unblocked');
                      },
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            key: const Key('owner-help'),
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & support'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.ownerHelp),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('switch-to-player'),
          onPressed: () => ref.read(sessionProvider.notifier).setMode(AppMode.player),
          icon: const Icon(Icons.swap_horiz),
          label: const Text('Switch to Player mode'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('owner-logout'),
          onPressed: () {
            ref.invalidate(bookingDraftProvider);
            ref.read(sessionProvider.notifier).logout();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
