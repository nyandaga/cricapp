import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/booking.dart';
import '../data/models/playing_xi.dart';
import '../data/models/preference.dart';
import '../data/models/team.dart';
import '../data/models/team_member.dart';
import '../data/repositories/booking_repository.dart';
import 'data_providers.dart';
import 'repository_providers.dart';

/// All writes go through here so every mutation refreshes the data providers
/// (which keeps the player and owner views of the same booking in sync).
class AppActions {
  AppActions(this._ref);
  final Ref _ref;

  void _changed() => _ref.read(dataRevisionProvider.notifier).bump();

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

  // ---- teams and preferences ----------------------------------------------

  Future<Team> createTeam({
    required String name,
    required String homeArea,
    required String captainId,
    required String captainName,
  }) async =>
      _done(await _ref.read(teamRepositoryProvider).createTeam(
            name: name,
            homeArea: homeArea,
            captainId: captainId,
            captainName: captainName,
          ));

  Future<Team> addMember(String teamId,
          {required String name, required PlayerRole role}) async =>
      _done(await _ref
          .read(teamRepositoryProvider)
          .addMember(teamId, name: name, role: role));

  Future<void> savePlayingXi(PlayingXi xi) async {
    await _ref.read(teamRepositoryProvider).savePlayingXi(xi);
    _changed();
  }

  Future<void> savePreference(String userId, Preference preference) async {
    await _ref.read(preferenceRepositoryProvider).savePreference(userId, preference);
    _changed();
  }
}

final appActionsProvider = Provider<AppActions>((ref) => AppActions(ref));
