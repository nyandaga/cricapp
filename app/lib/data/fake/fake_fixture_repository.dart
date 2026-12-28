import '../models/fixture.dart';
import '../repositories/exceptions.dart';
import '../repositories/fixture_repository.dart';
import 'fake_store.dart';

class FakeFixtureRepository implements FixtureRepository {
  FakeFixtureRepository(this._s);
  final FakeStore _s;

  int _indexOf(String id) {
    final i = _s.fixtures.indexWhere((f) => f.id == id);
    if (i < 0) throw const NotFoundException('Match');
    return i;
  }

  @override
  Future<List<Fixture>> getFixtures(String teamId) async {
    await _s.wait(0.5);
    return _s.fixtures.where((f) => f.teamId == teamId).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  }

  @override
  Future<Fixture> getFixture(String id) async {
    await _s.wait(0.5);
    return _s.fixtures[_indexOf(id)];
  }

  @override
  Future<Fixture> addFixture(Fixture fixture) async {
    await _s.wait();
    final saved = fixture.copyWith(id: _s.nextId('match'));
    _s.fixtures.add(saved);
    return saved;
  }

  @override
  Future<void> setStatus(String fixtureId, FixtureStatus status) async {
    await _s.wait(0.5);
    final i = _indexOf(fixtureId);
    _s.fixtures[i] = _s.fixtures[i].copyWith(status: status);
  }

  @override
  Future<void> setResult(String fixtureId, MatchResult? result) async {
    await _s.wait(0.5);
    final i = _indexOf(fixtureId);
    _s.fixtures[i] = _s.fixtures[i].withResult(result);
  }

  @override
  Future<void> deleteFixture(String fixtureId) async {
    await _s.wait();
    _s.fixtures.removeAt(_indexOf(fixtureId));
    _s.availability.remove(fixtureId);
    _s.matchXis.remove(fixtureId);
    _s.scorings.remove(fixtureId);
    _s.performances.removeWhere((p) => p.fixtureId == fixtureId);
  }

  @override
  Future<Map<String, Rsvp>> getAvailability(String fixtureId) async {
    await _s.wait(0.5);
    return Map.of(_s.availability[fixtureId] ?? const {});
  }

  @override
  Future<void> setAvailability(
      String fixtureId, String userId, Rsvp? rsvp) async {
    _indexOf(fixtureId);
    final answers = _s.availability.putIfAbsent(fixtureId, () => {});
    if (rsvp == null) {
      answers.remove(userId);
    } else {
      answers[userId] = rsvp;
    }
  }
}
