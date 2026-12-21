import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/ground.dart';
import '../../../data/models/preference.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';

class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pref = ref.watch(preferenceProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Preferences')),
      body: AsyncValueView(
        value: pref,
        onRetry: () => ref.invalidate(preferenceProvider),
        data: (p) => _Form(initial: p),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.initial});
  final Preference initial;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late Preference _p = widget.initial;
  bool _busy = false;

  static const _budgets = [500000, 750000, 1000000, 1500000];

  Future<void> _save() async {
    final user = ref.read(sessionProvider).user!;
    setState(() => _busy = true);
    await ref.read(appActionsProvider).savePreference(user.id, _p);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Preferences saved')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final areas = ref.watch(areasProvider).asData?.value ?? const [];
    Widget section(String title, Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              child,
            ],
          ),
        );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('We use these to suggest grounds and pre-fill your search.',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 16),
              section(
                'Ball type',
                Wrap(spacing: 8, children: [
                  ChoiceChip(
                    label: const Text('No preference'),
                    selected: _p.ballType == null,
                    onSelected: (_) => setState(() => _p = _p.copyWith(clearBallType: true)),
                  ),
                  for (final b in BallType.values)
                    ChoiceChip(
                      label: Text(b.label),
                      selected: _p.ballType == b,
                      onSelected: (_) => setState(() => _p = _p.copyWith(ballType: b)),
                    ),
                ]),
              ),
              section(
                'Time of day',
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final s in SessionPreference.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _p.session == s,
                      onSelected: (_) => setState(() => _p = _p.copyWith(session: s)),
                    ),
                ]),
              ),
              section(
                'Weekday or weekend',
                Wrap(spacing: 8, children: [
                  for (final d in DayPreference.values)
                    ChoiceChip(
                      label: Text(d.label),
                      selected: _p.day == d,
                      onSelected: (_) => setState(() => _p = _p.copyWith(day: d)),
                    ),
                ]),
              ),
              section(
                'Budget per session',
                Wrap(spacing: 8, runSpacing: 4, children: [
                  ChoiceChip(
                    label: const Text('No limit'),
                    selected: _p.maxBudgetPaise == null,
                    onSelected: (_) => setState(() => _p = _p.copyWith(clearBudget: true)),
                  ),
                  for (final b in _budgets)
                    ChoiceChip(
                      label: Text('Up to ${formatPaise(b)}'),
                      selected: _p.maxBudgetPaise == b,
                      onSelected: (_) => setState(() => _p = _p.copyWith(maxBudgetPaise: b)),
                    ),
                ]),
              ),
              section(
                'Preferred areas',
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final a in areas)
                    FilterChip(
                      label: Text(a.name),
                      selected: _p.areaIds.contains(a.id),
                      onSelected: (on) {
                        final ids = {..._p.areaIds};
                        on ? ids.add(a.id) : ids.remove(a.id);
                        setState(() => _p = _p.copyWith(areaIds: ids));
                      },
                    ),
                ]),
              ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              key: const Key('save-preferences'),
              onPressed: _busy ? null : _save,
              child: const Text('Save'),
            ),
          ),
        ),
      ],
    );
  }
}
