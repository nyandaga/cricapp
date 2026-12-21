import '../models/blocked_session.dart';
import '../models/booking.dart';
import '../models/ground.dart';
import '../models/review.dart';

class NewBookingRequest {
  const NewBookingRequest({
    required this.groundId,
    required this.sessionTemplateId,
    required this.date,
    required this.ballType,
    required this.addons,
    required this.teamId,
    required this.teamName,
    required this.userId,
    required this.contactPhone,
  });

  final String groundId;
  final String sessionTemplateId;
  final DateTime date;
  final BallType ballType;
  final List<BookingAddon> addons;
  final String teamId;
  final String teamName;
  final String userId;
  final String contactPhone;
}

class ManualBookingRequest {
  const ManualBookingRequest({
    required this.groundId,
    required this.sessionTemplateId,
    required this.date,
    required this.teamName,
    required this.contactPhone,
    required this.amountCollectedPaise,
    required this.paymentMode,
    required this.ownerId,
  });

  final String groundId;
  final String sessionTemplateId;
  final DateTime date;
  final String teamName;
  final String contactPhone;
  final int amountCollectedPaise;
  final PaymentMode paymentMode;
  final String ownerId;
}

abstract class BookingRepository {
  Future<List<Booking>> getBookingsForUser(String userId);
  Future<List<Booking>> getBookingsForGround(String groundId);
  Future<Booking> getBooking(String id);

  /// Reserves the session and holds it until paid. Throws
  /// [SlotUnavailableException] if it was taken meanwhile.
  Future<Booking> createPendingBooking(NewBookingRequest request);

  /// Fake payment: ~1.5 s, then confirmed or [PaymentFailedException].
  Future<Booking> confirmPayment(
    String bookingId, {
    required PaymentMode method,
    required bool simulateFailure,
  });

  /// Player cancellation uses the refund tiers; owner cancellation before the
  /// start refunds everything including the platform fee.
  Future<Booking> cancelBooking(String bookingId, {required bool byOwner});

  Future<Booking> createManualBooking(ManualBookingRequest request);
  Future<Booking> markCompleted(String bookingId);
  Future<Booking> markNoShow(String bookingId);

  Future<List<BlockedSession>> getBlockedSessions(String groundId);
  Future<void> blockSession({
    required String groundId,
    required DateTime date,
    required String reason,
    String? sessionTemplateId,
  });
  Future<void> unblockSession(String blockId);

  Future<Review?> getReviewForBooking(String bookingId);
  Future<void> addReview({
    required String bookingId,
    required String userId,
    required String userName,
    required int rating,
    required String comment,
  });
}
