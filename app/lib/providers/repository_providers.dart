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

final _fakeStoreProvider = Provider<FakeStore>(
  (ref) => SeedData.create(clock: ref.watch(clockProvider)),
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
