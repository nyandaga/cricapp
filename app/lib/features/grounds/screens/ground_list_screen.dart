import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/ground_providers.dart';
import '../widgets/ground_card.dart';
import '../widgets/ground_filter_sheet.dart';

class GroundListScreen extends ConsumerStatefulWidget {
  const GroundListScreen({super.key});

  @override
  ConsumerState<GroundListScreen> createState() => _GroundListScreenState();
}

class _GroundListScreenState extends ConsumerState<GroundListScreen> {
  final _search = TextEditingController();
  bool _showMap = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const GroundFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pre-apply saved preferences the first time this screen has them.
    ref.listen(preferenceProvider, (_, next) {
      final pref = next.asData?.value;
      if (pref != null) {
        ref.read(groundFilterProvider.notifier).applyPreferencesOnce(pref);
      }
    });
    final pref = ref.read(preferenceProvider).asData?.value;
    if (pref != null) {
      Future.microtask(
          () => ref.read(groundFilterProvider.notifier).applyPreferencesOnce(pref));
    }

    final filter = ref.watch(groundFilterProvider);
    final grounds = ref.watch(filteredGroundsProvider);
    final areas = ref.watch(areasProvider).asData?.value ?? const [];

    String areaLabel() {
      if (filter.areaIds.isEmpty) return 'Area';
      final names = areas
          .where((a) => filter.areaIds.contains(a.id))
          .map((a) => a.name)
          .toList();
      return names.length <= 2 ? names.join(', ') : '${names.length} areas';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grounds'),
        actions: [
          IconButton(
            key: const Key('toggle-map'),
            tooltip: _showMap ? 'Hide map' : 'Show map',
            icon: Icon(_showMap ? Icons.list : Icons.map_outlined),
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const Key('ground-search'),
              controller: _search,
              onChanged: ref.read(groundFilterProvider.notifier).setQuery,
              decoration: InputDecoration(
                hintText: 'Search by ground or area',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filter.query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          ref.read(groundFilterProvider.notifier).setQuery('');
                        },
                      ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                ActionChip(
                  avatar: const Icon(Icons.tune, size: 18),
                  label: const Text('Filters'),
                  onPressed: _openFilters,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(areaLabel()),
                  selected: filter.areaIds.isNotEmpty,
                  onSelected: (_) => _openFilters(),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(filter.ballType?.label ?? 'Ball type'),
                  selected: filter.ballType != null,
                  onSelected: (_) => _openFilters(),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(filter.maxPricePaise == null
                      ? 'Price'
                      : 'Up to ₹${filter.maxPricePaise! ~/ 100}'),
                  selected: filter.maxPricePaise != null,
                  onSelected: (_) => _openFilters(),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Floodlights'),
                  selected: filter.floodlights,
                  onSelected: (v) => ref
                      .read(groundFilterProvider.notifier)
                      .set(filter.copyWith(floodlights: v)),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(filter.pitchType?.label ?? 'Pitch type'),
                  selected: filter.pitchType != null,
                  onSelected: (_) => _openFilters(),
                ),
              ],
            ),
          ),
          if (filter.fromPreferences)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.favorite, size: 16, color: AppColors.green),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Using your preferences')),
                  TextButton(
                    key: const Key('clear-preferences'),
                    onPressed: () => ref.read(groundFilterProvider.notifier).clear(),
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: AsyncValueView(
              value: grounds,
              onRetry: () => ref.invalidate(groundCardsProvider),
              data: (list) {
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off,
                    title: 'No grounds match',
                    message: 'Try removing a filter or searching for something else.',
                    actionLabel: 'Clear filters',
                    onAction: () {
                      _search.clear();
                      ref.read(groundFilterProvider.notifier)
                        ..setQuery('')
                        ..clear();
                    },
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length + (_showMap ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    if (_showMap && i == 0) return const _MapPlaceholder();
                    final data = list[_showMap ? i - 1 : i];
                    return GroundCard(
                      data: data,
                      onTap: () => context.push(AppRoutes.ground(data.ground.id)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('map-placeholder'),
      height: 180,
      decoration: BoxDecoration(
        color: const Color(0xFFDDE7F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map, size: 48, color: AppColors.navy),
            SizedBox(height: 8),
            Text('Map preview: Google Maps in the real app'),
          ],
        ),
      ),
    );
  }
}
