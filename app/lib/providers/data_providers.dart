import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/area.dart';
import '../data/models/blocked_session.dart';
import '../data/models/booking.dart';
import '../data/models/fee_due.dart';
import '../data/models/fixture.dart';
import '../data/models/ground.dart';
import '../data/models/ground_addon.dart';
import '../data/models/match_performance.dart';
import '../data/models/match_scoring.dart';
import '../data/models/player_profile.dart';
import '../data/models/payout.dart';
import '../data/models/playing_xi.dart';
import '../data/models/preference.dart';
import '../data/models/pricing_rule.dart';
import '../data/models/review.dart';
import '../data/models/session_template.dart';
import '../data/models/team.dart';
import '../data/models/team_ground.dart';
import '../domain/stats.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

/// Bumped after every mutation so all data providers refetch. This keeps the
/// player and owner views of the same booking in sync.
class DataRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final dataRevisionProvider =
    NotifierProvider<DataRevisionNotifier, int>(DataRevisionNotifier.new);

/// Wall-clock "now" used by screens. Refreshes with the data.
final nowProvider = Provider<DateTime>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(clockProvider)();
});

final areasProvider = FutureProvider<List<Area>>(
  (ref) => ref.watch(groundRepositoryProvider).getAreas(),
);

final groundsProvider = FutureProvider<List<Ground>>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(groundRepositoryProvider).getGrounds();
});

final groundProvider = FutureProvider.family<Ground, String>((ref, id) {
  ref.watch(dataRevisionProvider);
  return ref.watch(groundRepositoryProvider).getGround(id);
});

final sessionTemplatesProvider =
    FutureProvider.family<List<SessionTemplate>, String>((ref, groundId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(groundRepositoryProvider).getSessionTemplates(groundId);
});

final pricingRulesProvider =
    FutureProvider.family<List<PricingRule>, String>((ref, groundId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(groundRepositoryProvider).getPricingRules(groundId);
});

final addonsProvider =
    FutureProvider.family<List<GroundAddon>, String>((ref, groundId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(groundRepositoryProvider).getAddons(groundId);
});

final reviewsProvider =
    FutureProvider.family<List<Review>, String>((ref, groundId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(groundRepositoryProvider).getReviews(groundId);
});

/// Bookings made by the logged-in player.
final myBookingsProvider = FutureProvider<List<Booking>>((ref) {
  ref.watch(dataRevisionProvider);
  final user = ref.watch(sessionProvider).user;
  if (user == null) return <Booking>[];
  return ref.watch(bookingRepositoryProvider).getBookingsForUser(user.id);
});

final groundBookingsProvider =
    FutureProvider.family<List<Booking>, String>((ref, groundId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(bookingRepositoryProvider).getBookingsForGround(groundId);
});

final bookingProvider = FutureProvider.family<Booking, String>((ref, id) {
  ref.watch(dataRevisionProvider);
  return ref.watch(bookingRepositoryProvider).getBooking(id);
});

final blockedSessionsProvider =
    FutureProvider.family<List<BlockedSession>, String>((ref, groundId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(bookingRepositoryProvider).getBlockedSessions(groundId);
});

final reviewForBookingProvider =
    FutureProvider.family<Review?, String>((ref, bookingId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(bookingRepositoryProvider).getReviewForBooking(bookingId);
});

final myTeamsProvider = FutureProvider<List<Team>>((ref) {
  ref.watch(dataRevisionProvider);
  final user = ref.watch(sessionProvider).user;
  if (user == null) return <Team>[];
  return ref.watch(teamRepositoryProvider).getTeamsForUser(user.id);
});

final teamProvider = FutureProvider.family<Team, String>((ref, id) {
  ref.watch(dataRevisionProvider);
  return ref.watch(teamRepositoryProvider).getTeam(id);
});

final playingXiProvider = FutureProvider.family<PlayingXi, String>((ref, teamId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(teamRepositoryProvider).getPlayingXi(teamId);
});

final fixturesProvider =
    FutureProvider.family<List<Fixture>, String>((ref, teamId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(fixtureRepositoryProvider).getFixtures(teamId);
});

final fixtureProvider = FutureProvider.family<Fixture, String>((ref, id) {
  ref.watch(dataRevisionProvider);
  return ref.watch(fixtureRepositoryProvider).getFixture(id);
});

final availabilityProvider =
    FutureProvider.family<Map<String, Rsvp>, String>((ref, fixtureId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(fixtureRepositoryProvider).getAvailability(fixtureId);
});

final matchXiProvider =
    FutureProvider.family<PlayingXi?, String>((ref, fixtureId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(teamRepositoryProvider).getMatchXi(fixtureId);
});

final duesProvider =
    FutureProvider.family<List<FeeDue>, String>((ref, teamId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(feeRepositoryProvider).getDues(teamId);
});

final teamGroundsProvider =
    FutureProvider.family<List<TeamGround>, String>((ref, teamId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(teamRepositoryProvider).getGrounds(teamId);
});

final myProfileProvider = FutureProvider<PlayerProfile>((ref) {
  ref.watch(dataRevisionProvider);
  final user = ref.watch(sessionProvider).user;
  if (user == null) return const PlayerProfile(userId: '');
  return ref
      .watch(playerRepositoryProvider)
      .getProfile(user.id, name: user.name);
});

/// The logged-in player's figures, each with its match.
final myStatLinesProvider = FutureProvider<List<StatLine>>((ref) async {
  ref.watch(dataRevisionProvider);
  final user = ref.watch(sessionProvider).user;
  if (user == null) return const [];
  final players = ref.watch(playerRepositoryProvider);
  final fixtures = ref.watch(fixtureRepositoryProvider);
  final performances = await players.getPerformances(user.id);
  return Future.wait([
    for (final p in performances)
      fixtures.getFixture(p.fixtureId).then((f) => StatLine(p, f)),
  ]);
});

/// Every player's figures in one team's matches, keyed by user id.
final teamStatLinesProvider =
    FutureProvider.family<Map<String, List<StatLine>>, String>(
        (ref, teamId) async {
  ref.watch(dataRevisionProvider);
  final players = ref.watch(playerRepositoryProvider);
  final fixtures =
      await ref.watch(fixtureRepositoryProvider).getFixtures(teamId);
  final perMatch = await Future.wait(
      [for (final f in fixtures) players.getMatchPerformances(f.id)]);
  final result = <String, List<StatLine>>{};
  for (var i = 0; i < fixtures.length; i++) {
    for (final p in perMatch[i]) {
      result.putIfAbsent(p.userId, () => []).add(StatLine(p, fixtures[i]));
    }
  }
  return result;
});

final matchPerformancesProvider =
    FutureProvider.family<List<MatchPerformance>, String>((ref, fixtureId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(playerRepositoryProvider).getMatchPerformances(fixtureId);
});

final scoringProvider =
    FutureProvider.family<MatchScoring?, String>((ref, fixtureId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(scoringRepositoryProvider).getScoring(fixtureId);
});

final preferenceProvider = FutureProvider<Preference>((ref) {
  ref.watch(dataRevisionProvider);
  final user = ref.watch(sessionProvider).user;
  if (user == null) return const Preference();
  return ref.watch(preferenceRepositoryProvider).getPreference(user.id);
});

final payoutsProvider =
    FutureProvider.family<List<Payout>, String>((ref, groundId) {
  ref.watch(dataRevisionProvider);
  return ref.watch(payoutRepositoryProvider).getPayouts(groundId);
});

final payoutProvider = FutureProvider.family<Payout, String>((ref, id) {
  ref.watch(dataRevisionProvider);
  return ref.watch(payoutRepositoryProvider).getPayout(id);
});

/// The ground owned by the logged-in owner (Greenfield for the demo owner).
final ownerGroundProvider = FutureProvider<Ground>((ref) async {
  final user = ref.watch(sessionProvider).user;
  final grounds = await ref.watch(groundsProvider.future);
  return grounds.firstWhere(
    (g) => g.ownerId == user?.id,
    orElse: () => grounds.first,
  );
});
