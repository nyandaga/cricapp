import '../core/utils/dates.dart';
import '../data/models/blocked_session.dart';
import '../data/models/booking.dart';
import '../data/models/session_template.dart';
import 'pricing.dart';

/// Monday of the week containing [d].
DateTime weekStartOf(DateTime d) {
  final day = dateOnly(d);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

/// Bookings that count towards revenue and occupancy: not cancelled/expired
/// and not still waiting for payment.
bool isEarning(Booking b) =>
    b.status == BookingStatus.confirmed ||
    b.status == BookingStatus.completed ||
    b.status == BookingStatus.noShow;

/// Sessions that do not contain another session (Full day contains Morning, so
/// it is not atomic). Occupancy is counted over atomic sessions so a Full day
/// booking fills both Morning and Afternoon.
List<SessionTemplate> atomicTemplates(List<SessionTemplate> templates) => [
  for (final t in templates)
    if (!templates.any(
      (u) =>
          u.id != t.id &&
          u.startMinutes >= t.startMinutes &&
          u.endMinutes <= t.endMinutes,
    ))
      t,
];

class Occupancy {
  const Occupancy({required this.occupied, required this.capacity});

  final int occupied;
  final int capacity;

  int get percent => capacity == 0 ? 0 : (occupied * 100 / capacity).round();
}

/// Share of bookable sessions in the 7 days from [weekStart] that are booked.
/// Blocked sessions are not part of the capacity.
Occupancy weeklyOccupancy({
  required List<SessionTemplate> templates,
  required List<Booking> bookings,
  required List<BlockedSession> blocks,
  required DateTime weekStart,
}) {
  final atoms = atomicTemplates(templates);
  var occupied = 0;
  var capacity = 0;
  for (var i = 0; i < 7; i++) {
    final day = dateOnly(weekStart).add(Duration(days: i));
    for (final t in atoms) {
      if (!t.dayTypes.contains(dayTypeFor(day))) continue;
      final blocked = blocks.any(
        (b) =>
            isSameDay(b.date, day) &&
            (b.isWholeDay ||
                templates
                    .firstWhere(
                      (x) => x.id == b.sessionTemplateId,
                      orElse: () => t,
                    )
                    .overlaps(t)),
      );
      if (blocked) continue;
      capacity++;
      final booked = bookings.any(
        (b) =>
            isEarning(b) &&
            isSameDay(b.date, day) &&
            templates
                .firstWhere((x) => x.id == b.sessionTemplateId, orElse: () => t)
                .overlaps(t),
      );
      if (booked) occupied++;
    }
  }
  return Occupancy(occupied: occupied, capacity: capacity);
}

/// "98••••••21" style masking for booking contacts.
String maskPhone(String phone) {
  if (phone.length < 4) return phone;
  return '${phone.substring(0, 2)}${'•' * (phone.length - 4)}${phone.substring(phone.length - 2)}';
}

enum OwnerSlotState { free, booked, blocked, pastFree }

class OwnerSlot {
  const OwnerSlot(this.state, {this.booking, this.block});

  final OwnerSlotState state;
  final Booking? booking;
  final BlockedSession? block;
}

/// State of one session on one day, as the owner sees it: unlike the player
/// view, finished bookings still show as booked and unused past sessions are
/// "pastFree" (nothing can be done with them).
OwnerSlot ownerSlot({
  required SessionTemplate template,
  required DateTime date,
  required DateTime now,
  required List<SessionTemplate> templates,
  required List<Booking> bookings,
  required List<BlockedSession> blocks,
}) {
  final day = dateOnly(date);
  SessionTemplate byId(String id) =>
      templates.firstWhere((t) => t.id == id, orElse: () => template);

  for (final b in bookings) {
    final occupies = b.status == BookingStatus.pendingPayment || isEarning(b);
    if (!occupies || !isSameDay(b.date, day)) continue;
    if (byId(b.sessionTemplateId).overlaps(template)) {
      return OwnerSlot(OwnerSlotState.booked, booking: b);
    }
  }
  for (final bl in blocks) {
    if (!isSameDay(bl.date, day)) continue;
    if (bl.isWholeDay || byId(bl.sessionTemplateId!).overlaps(template)) {
      return OwnerSlot(OwnerSlotState.blocked, block: bl);
    }
  }
  if (!template.startOn(day).isAfter(now)) {
    return const OwnerSlot(OwnerSlotState.pastFree);
  }
  return const OwnerSlot(OwnerSlotState.free);
}
