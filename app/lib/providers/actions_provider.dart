import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/booking.dart';
import '../data/models/fixture.dart';
import '../data/models/ground.dart';
import '../data/models/ground_addon.dart';
import '../data/models/match_performance.dart';
import '../data/models/match_scoring.dart';
import '../data/models/player_profile.dart';
import '../data/models/pricing_rule.dart';
import '../data/models/playing_xi.dart';
import '../data/models/preference.dart';
import '../data/models/team.dart';
import '../data/models/team_ground.dart';
import '../data/models/team_member.dart';
import '../data/repositories/booking_repository.dart';
import '../domain/scoring.dart';
import 'data_providers.dart';
import 'repository_providers.dart';
import 'session_provider.dart';

/// All writes go through here so every mutation refreshes the data providers
/// (which keeps the player and owner views of the same booking in sync).
class AppActions {
  AppActions(this._ref);
  final Ref _ref;

  void _changed() {
    _ref.read(dataRevisionProvider.notifier).bump();
    // Not awaited: the screen need not wait for the disk.
    _ref.read(persistProvider)();
  }

  Future<void> resetData() async {
    await _ref.read(resetDataProvider)();
    _ref.read(sessionProvider.notifier).rename(demoPlayerUser.name);
    _ref.read(dataRevisionProvider.notifier).bump();
  }

  T _done<T>(T value) {
    _changed();
    return value;
  }

  // ---- bookings -----------------------------------------------------------

  Future<Booking> createPendingBooking(NewBookingRequest r) async =>
      _done(await _ref.read(bookingRepositoryProvider).createPendingBooking(r));

  Future<Booking> confirmPayment(
    String bookingId, {
    required PaymentMode method,
    required bool simulateFailure,
  }) async {
    try {
      final booking = await _ref.read(bookingRepositoryProvider).confirmPayment(
            bookingId,
            method: method,
            simulateFailure: simulateFailure,
          );
      return booking;
    } finally {
      _changed();
    }
  }

  Future<Booking> cancelBooking(String id, {bool byOwner = false}) async =>
      _done(await _ref
          .read(bookingRepositoryProvider)
          .cancelBooking(id, byOwner: byOwner));

  Future<void> addReview({
    required String bookingId,
    required String userId,
    required String userName,
    required int rating,
    required String comment,
  }) async {
    await _ref.read(bookingRepositoryProvider).addReview(
          bookingId: bookingId,
          userId: userId,
          userName: userName,
          rating: rating,
          comment: comment,
        );
    _changed();
  }

  // ---- owner --------------------------------------------------------------

  Future<Booking> createManualBooking(ManualBookingRequest r) async =>
      _done(await _ref.read(bookingRepositoryProvider).createManualBooking(r));

  Future<Booking> markCompleted(String id) async =>
      _done(await _ref.read(bookingRepositoryProvider).markCompleted(id));

  Future<Booking> markNoShow(String id) async =>
      _done(await _ref.read(bookingRepositoryProvider).markNoShow(id));

  Future<void> blockSession({
    required String groundId,
    required DateTime date,
    required String reason,
    String? sessionTemplateId,
  }) async {
    await _ref.read(bookingRepositoryProvider).blockSession(
          groundId: groundId,
          date: date,
          reason: reason,
          sessionTemplateId: sessionTemplateId,
        );
    _changed();
  }

  Future<void> unblockSession(String blockId) async {
    await _ref.read(bookingRepositoryProvider).unblockSession(blockId);
    _changed();
  }

  Future<void> updateGround(Ground ground) async {
    await _ref.read(groundRepositoryProvider).updateGround(ground);
    _changed();
  }

  Future<void> updatePrice(String templateId, DayType type, int paise) async {
    await _ref.read(groundRepositoryProvider).updatePrice(templateId, type, paise);
    _changed();
  }

  Future<void> updateAddon(GroundAddon addon) async {
    await _ref.read(groundRepositoryProvider).updateAddon(addon);
    _changed();
  }

  // ---- teams and preferences ----------------------------------------------

  Future<Team> createTeam({
    required String name,
    required String homeArea,
    required String captainId,
    required String captainName,
    String captainPhone = '',
    String shortName = '',
    String upiId = '',
    String upiPayeeName = '',
  }) async =>
      _done(await _ref.read(teamRepositoryProvider).createTeam(
            name: name,
            homeArea: homeArea,
            captainId: captainId,
            captainName: captainName,
            captainPhone: captainPhone,
            shortName: shortName,
            upiId: upiId,
            upiPayeeName: upiPayeeName,
          ));

  Future<Team> updateTeam(Team team) async =>
      _done(await _ref.read(teamRepositoryProvider).updateTeam(team));

  Future<Team> joinTeam(
    String code, {
    required String userId,
    required String name,
    required String phone,
  }) async =>
      _done(await _ref
          .read(teamRepositoryProvider)
          .joinTeam(code, userId: userId, name: name, phone: phone));

  Future<Team> addMember(
    String teamId, {
    required String name,
    required PlayerRole role,
    String phone = '',
    int? jersey,
  }) async =>
      _done(await _ref.read(teamRepositoryProvider).addMember(teamId,
          name: name, role: role, phone: phone, jersey: jersey));

  Future<Team> removeMember(String teamId, String userId) async => _done(
      await _ref.read(teamRepositoryProvider).removeMember(teamId, userId));

  Future<void> savePlayingXi(PlayingXi xi) async {
    await _ref.read(teamRepositoryProvider).savePlayingXi(xi);
    _changed();
  }

  Future<Fixture> addFixture(Fixture fixture) async =>
      _done(await _ref.read(fixtureRepositoryProvider).addFixture(fixture));

  Future<void> setFixtureStatus(String id, FixtureStatus status) async {
    await _ref.read(fixtureRepositoryProvider).setStatus(id, status);
    _changed();
  }

  Future<void> deleteFixture(String id) async {
    await _ref.read(fixtureRepositoryProvider).deleteFixture(id);
    _changed();
  }

  Future<void> setAvailability(
      String fixtureId, String userId, Rsvp? rsvp) async {
    await _ref
        .read(fixtureRepositoryProvider)
        .setAvailability(fixtureId, userId, rsvp);
    _changed();
  }

  Future<int> raiseFee({
    required String teamId,
    required Map<String, String> players,
    required String description,
    required int amountPaise,
    String? fixtureId,
  }) async =>
      _done(await _ref.read(feeRepositoryProvider).raise(
            teamId: teamId,
            players: players,
            description: description,
            amountPaise: amountPaise,
            fixtureId: fixtureId,
          ));

  Future<void> setDuePaid(String dueId, {required bool paid}) async {
    await _ref.read(feeRepositoryProvider).setPaid(dueId, paid: paid);
    _changed();
  }

  Future<void> addTeamGround(TeamGround ground) async {
    await _ref.read(teamRepositoryProvider).addGround(ground);
    _changed();
  }

  Future<void> removeTeamGround(String id) async {
    await _ref.read(teamRepositoryProvider).removeGround(id);
    _changed();
  }

  Future<void> saveProfile(PlayerProfile profile) async {
    await _ref.read(playerRepositoryProvider).saveProfile(profile);
    _ref.read(sessionProvider.notifier).rename(profile.name);
    _changed();
  }

  Future<void> savePerformance(MatchPerformance performance) async {
    await _ref.read(playerRepositoryProvider).savePerformance(performance);
    _changed();
  }

  Future<void> setMatchResult(String fixtureId, MatchResult result) async {
    await _ref.read(fixtureRepositoryProvider).setResult(fixtureId, result);
    _changed();
  }

  /// Saves a scored match. Its result and our players' figures are filled in
  /// when it finishes, and taken back if an undo reopens it.
  Future<void> saveScoring(MatchScoring next,
      {required String homeName, required String awayName}) async {
    final repo = _ref.read(scoringRepositoryProvider);
    final previous = await repo.getScoring(next.fixtureId);
    final wasFinished = previous != null && MatchState(previous).finished;
    final state = MatchState(next);
    final result =
        matchResult(next, state, homeName: homeName, awayName: awayName);
    await repo.saveScoring(next,
        figures: result != null
            ? performancesFrom(next, state)
            : wasFinished
                ? const []
                : null);
    if (result != null || wasFinished) {
      await _ref
          .read(fixtureRepositoryProvider)
          .setResult(next.fixtureId, result?.result);
    }
    _changed();
  }

  Future<void> deleteScoring(String fixtureId) async {
    await _ref.read(scoringRepositoryProvider).deleteScoring(fixtureId);
    _changed();
  }

  Future<void> savePreference(String userId, Preference preference) async {
    await _ref.read(preferenceRepositoryProvider).savePreference(userId, preference);
    _changed();
  }
}

final appActionsProvider = Provider<AppActions>((ref) => AppActions(ref));
