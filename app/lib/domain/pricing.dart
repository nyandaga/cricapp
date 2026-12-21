import '../core/config/business_config.dart';
import '../core/utils/dates.dart';
import '../data/models/booking.dart';
import '../data/models/pricing_rule.dart';

/// Saturday, Sunday and listed public holidays are priced as weekend.
DayType dayTypeFor(DateTime date, {List<DateTime>? holidays}) {
  final d = dateOnly(date);
  if (d.weekday == DateTime.saturday || d.weekday == DateTime.sunday) {
    return DayType.weekend;
  }
  for (final h in holidays ?? BusinessConfig.publicHolidays) {
    if (isSameDay(h, d)) return DayType.weekend;
  }
  return DayType.weekday;
}

/// Session price in paise for [date], or null when no rule exists.
int? sessionPriceFor(
  List<PricingRule> rules,
  String sessionTemplateId,
  DateTime date, {
  List<DateTime>? holidays,
}) {
  final type = dayTypeFor(date, holidays: holidays);
  for (final r in rules) {
    if (r.sessionTemplateId == sessionTemplateId && r.dayType == type) {
      return r.pricePaise;
    }
  }
  return null;
}

/// Owner commission in paise: [BusinessConfig.appCommissionBps] of
/// session + add-ons on app bookings, nothing on offline bookings.
int commissionFor(int baseAmountPaise, BookingSource source) {
  final bps = source == BookingSource.app
      ? BusinessConfig.appCommissionBps
      : BusinessConfig.manualCommissionBps;
  return (baseAmountPaise * bps + 5000) ~/ 10000;
}

class PriceBreakdown {
  const PriceBreakdown({
    required this.sessionPaise,
    required this.addonsPaise,
    required this.feePaise,
    required this.commissionPaise,
  });

  final int sessionPaise;
  final int addonsPaise;

  /// Platform fee paid by the team.
  final int feePaise;
  final int commissionPaise;

  int get basePaise => sessionPaise + addonsPaise;
  int get totalPaise => basePaise + feePaise;
  int get ownerAmountPaise => basePaise - commissionPaise;
}

/// Total = session + Σ(add-on price × qty) + platform fee (app bookings only).
PriceBreakdown priceBooking({
  required int sessionPaise,
  required List<BookingAddon> addons,
  required BookingSource source,
}) {
  final addonsPaise = addons.fold<int>(0, (sum, a) => sum + a.totalPaise);
  final fee =
      source == BookingSource.app ? BusinessConfig.platformFeePaise : 0;
  return PriceBreakdown(
    sessionPaise: sessionPaise,
    addonsPaise: addonsPaise,
    feePaise: fee,
    commissionPaise: commissionFor(sessionPaise + addonsPaise, source),
  );
}
