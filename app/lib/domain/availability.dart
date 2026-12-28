import '../core/config/business_config.dart';
import '../core/utils/dates.dart';
import '../data/models/blocked_session.dart';
import '../data/models/booking.dart';
import '../data/models/session_template.dart';
import 'pricing.dart';

enum SlotStatus {
  /// The ground does not offer this session on this kind of day.
  notOffered,

  /// The session has already started (or the date is past).
  past,
  booked,
  blocked,
  available,
}

class SlotAvailability {
  const SlotAvailability(this.status, {this.booking, this.block});

  final SlotStatus status;

  /// The booking that makes the slot `booked` (may be an overlapping session).
  final Booking? booking;

  /// The block that makes the slot `blocked`.
  final BlockedSession? block;

  bool get isAvailable => status == SlotStatus.available;
}

/// Whether [date] can still be booked: today up to the booking window.
bool isWithinBookingWindow(DateTime date, DateTime now) {
  final today = dateOnly(now);
  final d = dateOnly(date);
  final last = today.add(
    const Duration(days: BusinessConfig.bookingWindowDays - 1),
  );
  return !d.isBefore(today) && !d.isAfter(last);
}

/// Works out the state of [template] on [date].
///
/// A session is available when (a) the ground offers it that day type, (b) it
/// has not started, (c) it is not blocked, and (d) no pending/confirmed booking
/// overlaps it. Full day overlaps Morning and Afternoon, and vice versa.
SlotAvailability checkSlot({
  required SessionTemplate template,
  required DateTime date,
  required DateTime now,
  required List<SessionTemplate> groundTemplates,
  required List<Booking> bookings,
  required List<BlockedSession> blocks,
  List<DateTime>? holidays,
}) {
  final day = dateOnly(date);
  if (!template.dayTypes.contains(dayTypeFor(day, holidays: holidays))) {
    return const SlotAvailability(SlotStatus.notOffered);
  }
  if (!template.startOn(day).isAfter(now)) {
    return const SlotAvailability(SlotStatus.past);
  }

  SessionTemplate? byId(String id) {
    for (final t in groundTemplates) {
      if (t.id == id) return t;
    }
    return null;
  }

  for (final b in bookings) {
    if (!b.blocksSession || b.groundId != template.groundId) continue;
    if (!isSameDay(b.date, day)) continue;
    final other = byId(b.sessionTemplateId);
    if (other != null && other.overlaps(template)) {
      return SlotAvailability(SlotStatus.booked, booking: b);
    }
  }

  for (final block in blocks) {
    if (block.groundId != template.groundId) continue;
    if (!isSameDay(block.date, day)) continue;
    if (block.isWholeDay) {
      return SlotAvailability(SlotStatus.blocked, block: block);
    }
    final other = byId(block.sessionTemplateId!);
    if (other != null && other.overlaps(template)) {
      return SlotAvailability(SlotStatus.blocked, block: block);
    }
  }
  return const SlotAvailability(SlotStatus.available);
}
