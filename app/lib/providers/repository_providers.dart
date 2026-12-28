import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake/fake_booking_repository.dart';
import '../data/fake/fake_fee_repository.dart';
import '../data/fake/fake_fixture_repository.dart';
import '../data/fake/fake_ground_repository.dart';
import '../data/fake/fake_misc_repositories.dart';
import '../data/fake/fake_player_repository.dart';
import '../data/fake/fake_scoring_repository.dart';
import '../data/fake/fake_store.dart';
import '../data/fake/fake_team_repository.dart';
import '../data/fake/seed_data.dart';
import '../data/local/data_storage.dart';
import '../data/local/store_codec.dart';
import '../data/repositories/booking_repository.dart';
import '../data/repositories/fee_repository.dart';
import '../data/repositories/fixture_repository.dart';
import '../data/repositories/ground_repository.dart';
import '../data/repositories/payout_repository.dart';
import '../data/repositories/player_repository.dart';
import '../data/repositories/scoring_repository.dart';
import '../data/repositories/preference_repository.dart';
import '../data/repositories/team_repository.dart';

/// The ONLY place that knows about the fake data layer. To move to Supabase,
/// change the providers below to return `Supabase*Repository` implementations
/// (to be added under `data/supabase/`). Nothing else needs to change.

/// Current time. Overridable in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Where data is kept between runs. Null (as in tests) keeps it in memory only.
final dataStorageProvider = Provider<DataStorage?>((ref) => null);

/// The sample data, replaced by what was saved if there is any.
final _fakeStoreProvider = Provider<FakeStore>((ref) {
  final clock = ref.watch(clockProvider);
  final saved = ref.watch(dataStorageProvider)?.saved;
  final store = SeedData.create(clock: clock);
  if (saved == null) return store;
  try {
    restoreStore(store, saved);
    return store;
  } catch (e) {
    debugPrint('Saved data could not be read: $e');
    return SeedData.create(clock: clock);
  }
});

/// Writes the current data out. Call after every change.
final persistProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    await ref
        .read(dataStorageProvider)
        ?.save(encodeStore(ref.read(_fakeStoreProvider)));
  },
);

/// Throws away saved data and goes back to the sample data.
final resetDataProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    await ref.read(dataStorageProvider)?.clear();
    ref.invalidate(_fakeStoreProvider);
  },
);

/// The name a player saved for themselves, if any.
final savedNameProvider = Provider<String? Function(String)>(
  (ref) => (userId) => ref.read(_fakeStoreProvider).profiles[userId]?.name,
);

final groundRepositoryProvider = Provider<GroundRepository>(
  (ref) => FakeGroundRepository(ref.watch(_fakeStoreProvider)),
);

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => FakeBookingRepository(ref.watch(_fakeStoreProvider)),
);

final teamRepositoryProvider = Provider<TeamRepository>(
  (ref) => FakeTeamRepository(ref.watch(_fakeStoreProvider)),
);

final fixtureRepositoryProvider = Provider<FixtureRepository>(
  (ref) => FakeFixtureRepository(ref.watch(_fakeStoreProvider)),
);

final feeRepositoryProvider = Provider<FeeRepository>(
  (ref) => FakeFeeRepository(ref.watch(_fakeStoreProvider)),
);

final playerRepositoryProvider = Provider<PlayerRepository>(
  (ref) => FakePlayerRepository(ref.watch(_fakeStoreProvider)),
);

final scoringRepositoryProvider = Provider<ScoringRepository>(
  (ref) => FakeScoringRepository(ref.watch(_fakeStoreProvider)),
);

final preferenceRepositoryProvider = Provider<PreferenceRepository>(
  (ref) => FakePreferenceRepository(ref.watch(_fakeStoreProvider)),
);

final payoutRepositoryProvider = Provider<PayoutRepository>(
  (ref) => FakePayoutRepository(ref.watch(_fakeStoreProvider)),
);
