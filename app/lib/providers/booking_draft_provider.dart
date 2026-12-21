import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/booking.dart';
import '../data/models/ground.dart';

/// The booking being put together in the player flow:
/// session picker -> add-ons -> checkout.
class BookingDraft {
  const BookingDraft({
    this.groundId,
    this.date,
    this.sessionTemplateId,
    this.ballType,
    this.addonQty = const {},
    this.teamId,
    this.paymentMethod = PaymentMode.upi,
    this.simulateFailure = false,
    this.pendingBookingId,
  });

  final String? groundId;
  final DateTime? date;
  final String? sessionTemplateId;
  final BallType? ballType;

  /// addonId -> quantity (only quantities above zero).
  final Map<String, int> addonQty;
  final String? teamId;
  final PaymentMode paymentMethod;

  /// Prototype switch on the payment sheet.
  final bool simulateFailure;

  /// Set once the session is held, so a payment retry reuses it.
  final String? pendingBookingId;

  BookingDraft copyWith({
    String? groundId,
    DateTime? date,
    String? sessionTemplateId,
    bool clearSession = false,
    BallType? ballType,
    Map<String, int>? addonQty,
    String? teamId,
    PaymentMode? paymentMethod,
    bool? simulateFailure,
    String? pendingBookingId,
    bool clearPending = false,
  }) =>
      BookingDraft(
        groundId: groundId ?? this.groundId,
        date: date ?? this.date,
        sessionTemplateId:
            clearSession ? null : (sessionTemplateId ?? this.sessionTemplateId),
        ballType: ballType ?? this.ballType,
        addonQty: addonQty ?? this.addonQty,
        teamId: teamId ?? this.teamId,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        simulateFailure: simulateFailure ?? this.simulateFailure,
        pendingBookingId:
            clearPending ? null : (pendingBookingId ?? this.pendingBookingId),
      );
}

class BookingDraftNotifier extends Notifier<BookingDraft> {
  @override
  BookingDraft build() => const BookingDraft();

  /// Starts a fresh draft for [groundId].
  void start(String groundId) => state = BookingDraft(groundId: groundId);

  void selectDate(DateTime date) =>
      state = state.copyWith(date: date, clearSession: true, clearPending: true);

  void selectSession(String templateId, DateTime date) => state = state
      .copyWith(sessionTemplateId: templateId, date: date, clearPending: true);

  void selectBall(BallType ball) => state = state.copyWith(ballType: ball);

  void setAddonQty(String addonId, int qty) {
    final map = {...state.addonQty};
    if (qty <= 0) {
      map.remove(addonId);
    } else {
      map[addonId] = qty;
    }
    state = state.copyWith(addonQty: map, clearPending: true);
  }

  void selectTeam(String teamId) => state = state.copyWith(teamId: teamId);

  void selectPayment(PaymentMode m) => state = state.copyWith(paymentMethod: m);

  void setSimulateFailure(bool v) => state = state.copyWith(simulateFailure: v);

  void setPending(String bookingId) =>
      state = state.copyWith(pendingBookingId: bookingId);

  void clearPending() => state = state.copyWith(clearPending: true);

  void reset() => state = const BookingDraft();
}

final bookingDraftProvider =
    NotifierProvider<BookingDraftNotifier, BookingDraft>(BookingDraftNotifier.new);
