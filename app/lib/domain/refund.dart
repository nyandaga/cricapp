import '../core/config/business_config.dart';
import '../data/models/booking.dart';

class RefundResult {
  const RefundResult({required this.percent, required this.refundPaise});

  /// Share of session + add-ons that is refunded (0, 50 or 100).
  final int percent;
  final int refundPaise;
}

/// Default cancellation policy for a team cancelling an app booking.
///
/// More than 48 h before start: 100% of session + add-ons. From 24 h to 48 h:
/// 50%. Under 24 h: nothing. The platform fee is never refunded.
RefundResult refundForPlayerCancellation({
  required int sessionPaise,
  required int addonsPaise,
  required DateTime startAt,
  required DateTime now,
}) {
  final hours = startAt.difference(now).inMinutes / 60.0;
  final base = sessionPaise + addonsPaise;
  int percent;
  if (hours > BusinessConfig.fullRefundHours) {
    percent = 100;
  } else if (hours >= BusinessConfig.partialRefundHours) {
    percent = BusinessConfig.partialRefundPercent;
  } else {
    percent = 0;
  }
  return RefundResult(percent: percent, refundPaise: base * percent ~/ 100);
}

/// When the owner cancels before the start, the team gets everything back,
/// including the platform fee. Offline bookings refund what was collected.
int refundForOwnerCancellation(Booking booking) => booking.totalPaise;
