import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money.dart';
import '../../../data/models/ground.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/ground_providers.dart';

/// Bottom sheet with every ground filter.
class GroundFilterSheet extends ConsumerStatefulWidget {
  const GroundFilterSheet({super.key});

  @override
  ConsumerState<GroundFilterSheet> createState() => _GroundFilterSheetState();
}

class _GroundFilterSheetState extends ConsumerState<GroundFilterSheet> {
  late GroundFilter _f = ref.read(groundFilterProvider);

  static const _prices = [500000, 700000, 1000000];

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(areasProvider).asData?.value ?? const [];
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 8, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text('Filters', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  TextButton(
                    key: const Key('filters-reset'),
                    onPressed: () => setState(() => _f = GroundFilter(query: _f.query)),
                    child: const Text('Reset'),
                  ),
                ],
              ),
              Text('Area', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in areas)
                    FilterChip(
                      label: Text(a.name),
                      selected: _f.areaIds.contains(a.id),
                      onSelected: (on) {
                        final ids = {..._f.areaIds};
                        on ? ids.add(a.id) : ids.remove(a.id);
                        setState(() => _f = _f.copyWith(areaIds: ids));
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Ball type', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final b in BallType.values)
                    ChoiceChip(
                      label: Text(b.label),
                      selected: _f.ballType == b,
                      onSelected: (on) => setState(() => _f = on
                          ? _f.copyWith(ballType: b)
                          : _f.copyWith(clearBall: true)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Starting price per session', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in _prices)
                    ChoiceChip(
                      label: Text('Up to ${formatPaise(p)}'),
                      selected: _f.maxPricePaise == p,
                      onSelected: (on) => setState(() => _f = on
                          ? _f.copyWith(maxPricePaise: p)
                          : _f.copyWith(clearPrice: true)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Pitch type', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in PitchType.values)
                    ChoiceChip(
                      label: Text(p.label),
                      selected: _f.pitchType == p,
                      onSelected: (on) => setState(() => _f = on
                          ? _f.copyWith(pitchType: p)
                          : _f.copyWith(clearPitch: true)),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Floodlights'),
                value: _f.floodlights,
                onChanged: (v) => setState(() => _f = _f.copyWith(floodlights: v)),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('filters-apply'),
                onPressed: () {
                  ref.read(groundFilterProvider.notifier).set(_f);
                  Navigator.of(context).pop();
                },
                child: const Text('Show grounds'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
