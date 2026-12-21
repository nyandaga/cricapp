import '../models/payout.dart';
import '../models/preference.dart';
import '../repositories/exceptions.dart';
import '../repositories/payout_repository.dart';
import '../repositories/preference_repository.dart';
import 'fake_store.dart';

class FakePreferenceRepository implements PreferenceRepository {
  FakePreferenceRepository(this._s);
  final FakeStore _s;

  @override
  Future<Preference> getPreference(String userId) async {
    await _s.wait(0.5);
    return _s.preferences[userId] ?? const Preference();
  }

  @override
  Future<void> savePreference(String userId, Preference preference) async {
    await _s.wait(0.5);
    _s.preferences[userId] = preference;
  }
}

class FakePayoutRepository implements PayoutRepository {
  FakePayoutRepository(this._s);
  final FakeStore _s;

  @override
  Future<List<Payout>> getPayouts(String groundId) async {
    await _s.wait();
    return _s.payouts.where((p) => p.groundId == groundId).toList()
      ..sort((a, b) => b.periodEnd.compareTo(a.periodEnd));
  }

  @override
  Future<Payout> getPayout(String id) async {
    await _s.wait(0.5);
    return _s.payouts.firstWhere(
      (p) => p.id == id,
      orElse: () => throw const NotFoundException('Payout'),
    );
  }
}
