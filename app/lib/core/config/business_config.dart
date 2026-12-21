/// Dummy business numbers. All are [VALIDATE] items in the research docs.
/// Keep every tunable number here so it can change in one place.
class BusinessConfig {
  const BusinessConfig._();

  /// Flat platform fee paid by the team on every app booking (₹49).
  static const int platformFeePaise = 4900;

  /// Owner commission on session + add-ons for app bookings, in basis points
  /// (600 = 6%). Offline (owner manual) bookings pay none.
  static const int appCommissionBps = 600;
  static const int manualCommissionBps = 0;

  /// How many days ahead a player can book.
  static const int bookingWindowDays = 14;

  /// How long an unpaid booking holds its session.
  static const int paymentHoldMinutes = 10;

  /// Default cancellation policy (hours before start).
  static const int fullRefundHours = 48;
  static const int partialRefundHours = 24;
  static const int partialRefundPercent = 50;

  /// Public holidays that are priced as weekend (fictional/illustrative).
  static final List<DateTime> publicHolidays = [
    DateTime(2026, 12, 25),
    DateTime(2027, 1, 1),
    DateTime(2027, 1, 14),
    DateTime(2027, 1, 26),
    DateTime(2027, 3, 8),
    DateTime(2027, 4, 14),
  ];

  static const String defaultCancellationPolicy =
      'Free cancellation more than 48 hours before start: 100% of session and '
      'add-ons refunded. 24–48 hours: 50% refunded. Under 24 hours: no refund. '
      'The platform fee is never refunded.';

  static const String supportPhone = '+91 90000 11122';
  static const String supportEmail = 'support@cricnation.example';
}
