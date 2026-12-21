import '../../core/utils/dates.dart';
import '../../domain/availability.dart';
import '../../domain/refund.dart';
import '../models/blocked_session.dart';
import '../models/booking.dart';
import '../models/review.dart';
import '../repositories/booking_repository.dart';
import '../repositories/exceptions.dart';
import 'fake_store.dart';

class FakeBookingRepository implements BookingRepository {
  FakeBookingRepository(this._s);
  final FakeStore _s;

  @override
  Future<List<Booking>> getBookingsForUser(String userId) async {
    await _s.wait();
    _s.expireStale();
    return _s.bookings.where((b) => b.bookedByUserId == userId).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  }

  @override
  Future<List<Booking>> getBookingsForGround(String groundId) async {
    await _s.wait();
    _s.expireStale();
    return _s.bookings.where((b) => b.groundId == groundId).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  }

  @override
  Future<Booking> getBooking(String id) async {
    await _s.wait(0.5);
    _s.expireStale();
    return _s.bookings[_s.indexOfBooking(id)];
  }

  void _assertAvailable(String groundId, String templateId, DateTime date) {
    _s.expireStale();
    final slot = checkSlot(
      template: _s.templateById(templateId),
      date: date,
      now: _s.now,
      groundTemplates: _s.templatesFor(groundId),
      bookings: _s.bookings,
      blocks: _s.blocks,
    );
    if (!slot.isAvailable) throw const SlotUnavailableException();
  }

  @override
  Future<Booking> createPendingBooking(NewBookingRequest r) async {
    await _s.wait();
    _assertAvailable(r.groundId, r.sessionTemplateId, r.date);
    final booking = _s.buildBooking(
      ground: _s.groundById(r.groundId),
      template: _s.templateById(r.sessionTemplateId),
      date: r.date,
      teamId: r.teamId,
      teamName: r.teamName,
      userId: r.userId,
      phone: r.contactPhone,
      status: BookingStatus.pendingPayment,
      source: BookingSource.app,
      ballType: r.ballType,
      addons: r.addons,
    );
    _s.bookings.add(booking);
    return booking;
  }

  @override
  Future<Booking> confirmPayment(
    String bookingId, {
    required PaymentMode method,
    required bool simulateFailure,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final i = _s.indexOfBooking(bookingId);
    final b = _s.bookings[i];
    if (b.status == BookingStatus.expired) {
      throw const SlotUnavailableException('Payment window expired. Please book again.');
    }
    if (simulateFailure) throw const PaymentFailedException();
    final confirmed = b.copyWith(status: BookingStatus.confirmed, paymentMode: method);
    _s.bookings[i] = confirmed;
    return confirmed;
  }

  @override
  Future<Booking> cancelBooking(String bookingId, {required bool byOwner}) async {
    await _s.wait();
    final i = _s.indexOfBooking(bookingId);
    final b = _s.bookings[i];
    if (b.status != BookingStatus.confirmed &&
        b.status != BookingStatus.pendingPayment) {
      throw const RuleViolationException('This booking cannot be cancelled.');
    }
    final now = _s.now;
    int refund;
    if (byOwner) {
      if (!b.startAt.isAfter(now)) {
        throw const RuleViolationException(
            'Bookings can only be cancelled before they start.');
      }
      refund = refundForOwnerCancellation(b);
    } else if (b.status == BookingStatus.pendingPayment) {
      refund = 0;
    } else {
      refund = refundForPlayerCancellation(
        sessionPaise: b.sessionPricePaise,
        addonsPaise: b.addonsPaise,
        startAt: b.startAt,
        now: now,
      ).refundPaise;
    }
    final cancelled = b.copyWith(
        status: BookingStatus.cancelled, cancelledAt: now, refundPaise: refund);
    _s.bookings[i] = cancelled;
    return cancelled;
  }

  @override
  Future<Booking> createManualBooking(ManualBookingRequest r) async {
    await _s.wait();
    _assertAvailable(r.groundId, r.sessionTemplateId, r.date);
    final ground = _s.groundById(r.groundId);
    final booking = _s.buildBooking(
      ground: ground,
      template: _s.templateById(r.sessionTemplateId),
      date: r.date,
      teamId: null,
      teamName: r.teamName,
      userId: r.ownerId,
      phone: r.contactPhone,
      status: BookingStatus.confirmed,
      source: BookingSource.ownerManual,
      ballType: ground.ballTypesAllowed.first,
      paymentMode: r.paymentMode,
      amountCollectedPaise: r.amountCollectedPaise,
    );
    _s.bookings.add(booking);
    return booking;
  }

  Booking _setStatus(String id, BookingStatus status) {
    final i = _s.indexOfBooking(id);
    final b = _s.bookings[i];
    if (!b.startAt.isBefore(_s.now)) {
      throw const RuleViolationException(
          'You can only update a booking after its start time.');
    }
    if (b.status != BookingStatus.confirmed) {
      throw const RuleViolationException('Only confirmed bookings can be updated.');
    }
    return _s.bookings[i] = b.copyWith(status: status);
  }

  @override
  Future<Booking> markCompleted(String bookingId) async {
    await _s.wait(0.5);
    return _setStatus(bookingId, BookingStatus.completed);
  }

  @override
  Future<Booking> markNoShow(String bookingId) async {
    await _s.wait(0.5);
    return _setStatus(bookingId, BookingStatus.noShow);
  }

  @override
  Future<List<BlockedSession>> getBlockedSessions(String groundId) async {
    await _s.wait(0.5);
    return _s.blocks.where((b) => b.groundId == groundId).toList();
  }

  @override
  Future<void> blockSession({
    required String groundId,
    required DateTime date,
    required String reason,
    String? sessionTemplateId,
  }) async {
    await _s.wait(0.5);
    _s.blocks.add(BlockedSession(
      id: _s.nextId('block'),
      groundId: groundId,
      date: dateOnly(date),
      sessionTemplateId: sessionTemplateId,
      reason: reason,
    ));
  }

  @override
  Future<void> unblockSession(String blockId) async {
    await _s.wait(0.5);
    _s.blocks.removeWhere((b) => b.id == blockId);
  }

  @override
  Future<Review?> getReviewForBooking(String bookingId) async {
    await _s.wait(0.3);
    for (final r in _s.reviews) {
      if (r.bookingId == bookingId) return r;
    }
    return null;
  }

  @override
  Future<void> addReview({
    required String bookingId,
    required String userId,
    required String userName,
    required int rating,
    required String comment,
  }) async {
    await _s.wait();
    final b = _s.bookings[_s.indexOfBooking(bookingId)];
    if (b.status != BookingStatus.completed) {
      throw const RuleViolationException('Only completed bookings can be reviewed.');
    }
    if (_s.reviews.any((r) => r.bookingId == bookingId)) {
      throw const RuleViolationException('You already reviewed this booking.');
    }
    _s.reviews.add(Review(
      id: _s.nextId('review'),
      groundId: b.groundId,
      userId: userId,
      userName: userName,
      bookingId: bookingId,
      rating: rating,
      comment: comment,
      createdAt: _s.now,
    ));
    final gi = _s.grounds.indexWhere((g) => g.id == b.groundId);
    final g = _s.grounds[gi];
    final total = g.rating * g.ratingCount + rating;
    final count = g.ratingCount + 1;
    _s.grounds[gi] = g.copyWith(
      rating: (total / count * 10).round() / 10,
      ratingCount: count,
    );
  }
}
