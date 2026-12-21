import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/ground.dart';
import '../data/models/preference.dart';
import 'data_providers.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

/// A ground plus what list cards need.
class GroundCardData {
  const GroundCardData({
    required this.ground,
    required this.areaName,
    required this.fromPricePaise,
  });

  final Ground ground;
  final String areaName;

  /// Cheapest weekday session price.
  final int fromPricePaise;
}

final groundCardsProvider = FutureProvider<List<GroundCardData>>((ref) async {
  final grounds = await ref.watch(groundsProvider.future);
  final areas = await ref.watch(areasProvider.future);
  final repo = ref.watch(groundRepositoryProvider);
  final ruleLists =
      await Future.wait(grounds.map((g) => repo.getPricingRules(g.id)));
  final result = <GroundCardData>[];
  for (var i = 0; i < grounds.length; i++) {
    final g = grounds[i];
    final rules = ruleLists[i];
    final from = rules.isEmpty
        ? 0
        : rules.map((r) => r.pricePaise).reduce((a, b) => a < b ? a : b);
    final areaName = areas
        .firstWhere((a) => a.id == g.areaId,
            orElse: () => areas.first)
        .name;
    result.add(GroundCardData(ground: g, areaName: areaName, fromPricePaise: from));
  }
  return result;
});

class GroundFilter {
  const GroundFilter({
    this.query = '',
    this.areaIds = const {},
    this.ballType,
    this.maxPricePaise,
    this.floodlights = false,
    this.pitchType,
    this.fromPreferences = false,
  });

  final String query;
  final Set<String> areaIds;
  final BallType? ballType;
  final int? maxPricePaise;
  final bool floodlights;
  final PitchType? pitchType;

  /// Filters were pre-filled from the user's saved preferences.
  final bool fromPreferences;

  bool get hasFilters =>
      areaIds.isNotEmpty ||
      ballType != null ||
      maxPricePaise != null ||
      floodlights ||
      pitchType != null;

  GroundFilter copyWith({
    String? query,
    Set<String>? areaIds,
    BallType? ballType,
    bool clearBall = false,
    int? maxPricePaise,
    bool clearPrice = false,
    bool? floodlights,
    PitchType? pitchType,
    bool clearPitch = false,
    bool? fromPreferences,
  }) =>
      GroundFilter(
        query: query ?? this.query,
        areaIds: areaIds ?? this.areaIds,
        ballType: clearBall ? null : (ballType ?? this.ballType),
        maxPricePaise: clearPrice ? null : (maxPricePaise ?? this.maxPricePaise),
        floodlights: floodlights ?? this.floodlights,
        pitchType: clearPitch ? null : (pitchType ?? this.pitchType),
        fromPreferences: fromPreferences ?? this.fromPreferences,
      );

  bool matches(GroundCardData c) {
    final g = c.ground;
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !g.name.toLowerCase().contains(q) &&
        !c.areaName.toLowerCase().contains(q)) {
      return false;
    }
    if (areaIds.isNotEmpty && !areaIds.contains(g.areaId)) return false;
    if (ballType != null && !g.ballTypesAllowed.contains(ballType)) return false;
    if (maxPricePaise != null && c.fromPricePaise > maxPricePaise!) return false;
    if (floodlights && !g.hasFloodlights) return false;
    if (pitchType != null && g.pitchType != pitchType) return false;
    return true;
  }
}

class GroundFilterNotifier extends Notifier<GroundFilter> {
  bool _prefsApplied = false;

  @override
  GroundFilter build() {
    // New login -> fresh filter.
    ref.watch(sessionProvider.select((s) => s.user?.id));
    _prefsApplied = false;
    return const GroundFilter();
  }

  void set(GroundFilter filter) => state = filter;

  void setQuery(String q) => state = state.copyWith(query: q);

  /// Pre-fills from saved preferences the first time the list opens.
  void applyPreferencesOnce(Preference pref) {
    if (_prefsApplied) return;
    _prefsApplied = true;
    if (pref.isEmpty) return;
    state = state.copyWith(
      areaIds: pref.areaIds,
      ballType: pref.ballType,
      maxPricePaise: pref.maxBudgetPaise,
      fromPreferences: true,
    );
  }

  void clear() => state = GroundFilter(query: state.query);
}

final groundFilterProvider =
    NotifierProvider<GroundFilterNotifier, GroundFilter>(GroundFilterNotifier.new);

final filteredGroundsProvider = Provider<AsyncValue<List<GroundCardData>>>((ref) {
  final filter = ref.watch(groundFilterProvider);
  return ref
      .watch(groundCardsProvider)
      .whenData((all) => all.where(filter.matches).toList());
});

/// Grounds matching the player's preferences, best rated first.
final recommendedGroundsProvider =
    FutureProvider<List<GroundCardData>>((ref) async {
  final all = await ref.watch(groundCardsProvider.future);
  final pref = await ref.watch(preferenceProvider.future);
  var matches = all.where((c) {
    final g = c.ground;
    if (pref.ballType != null && !g.ballTypesAllowed.contains(pref.ballType)) {
      return false;
    }
    if (pref.areaIds.isNotEmpty && !pref.areaIds.contains(g.areaId)) return false;
    if (pref.maxBudgetPaise != null && c.fromPricePaise > pref.maxBudgetPaise!) {
      return false;
    }
    return true;
  }).toList();
  if (matches.isEmpty) matches = List.of(all);
  matches.sort((a, b) => b.ground.rating.compareTo(a.ground.rating));
  return matches.take(6).toList();
});
