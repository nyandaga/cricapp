import '../models/fixture.dart';

abstract class FixtureRepository {
  Future<List<Fixture>> getFixtures(String teamId);
  Future<Fixture> getFixture(String id);

  /// Stores [fixture] under a new id and returns it.
  Future<Fixture> addFixture(Fixture fixture);
  Future<void> setStatus(String fixtureId, FixtureStatus status);
  Future<void> setResult(String fixtureId, MatchResult? result);
  Future<void> deleteFixture(String fixtureId);

  /// userId -> answer. Players who have not replied are absent.
  Future<Map<String, Rsvp>> getAvailability(String fixtureId);

  /// A null [rsvp] clears the answer.
  Future<void> setAvailability(String fixtureId, String userId, Rsvp? rsvp);
}
