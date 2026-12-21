import 'ground.dart';

enum BookingStatus {
  pendingPayment('Pending payment'),
  confirmed('Confirmed'),
  completed('Completed'),
  noShow('No-show'),
  cancelled('Cancelled'),
  expired('Expired');

  const BookingStatus(this.label);
  final String label;
}

enum BookingSource {
  app('App'),
  ownerManual('Offline');

  const BookingSource(this.label);
  final String label;
}

enum PaymentMode {
  upi('UPI'),
  card('Card'),
  cash('Cash');

  const PaymentMode(this.label);
  final String label;
}

class BookingAddon {
  const BookingAddon({
    required this.addonId,
    required this.name,
    required this.qty,
    required this.unitPricePaise,
  });

  final String addonId;
  final String name;
  final int qty;
  final int unitPricePaise;

  int get totalPaise => qty * unitPricePaise;
}

class Booking {
  const Booking({
    required this.id,
    required this.groundId,
    required this.groundName,
    required this.teamId,
    required this.teamName,
    required this.bookedByUserId,
    required this.contactPhone,
    required this.sessionTemplateId,
    required this.sessionName,
    required this.date,
    required this.startAt,
    required this.endAt,
    required this.status,
    required this.source,
    required this.ballType,
    required this.addons,
    required this.sessionPricePaise,
    required this.addonsPaise,
    required this.convenienceFeePaise,
    required this.totalPaise,
    required this.commissionPaise,
    required this.ownerAmountPaise,
    required this.createdAt,
    this.cancelledAt,
    this.refundPaise = 0,
    this.paymentMode,
    this.amountCollectedPaise,
  });

  final String id;
  final String groundId;
  final String groundName;
  final String? teamId;
  final String teamName;
  final String bookedByUserId;
  final String contactPhone;
  final String sessionTemplateId;
  final String sessionName;

  /// Date only (midnight).
  final DateTime date;
  final DateTime startAt;
  final DateTime endAt;
  final BookingStatus status;
  final BookingSource source;
  final BallType ballType;
  final List<BookingAddon> addons;
  final int sessionPricePaise;
  final int addonsPaise;
  final int convenienceFeePaise;
  final int totalPaise;
  final int commissionPaise;
  final int ownerAmountPaise;
  final DateTime createdAt;
  final DateTime? cancelledAt;
  final int refundPaise;
  final PaymentMode? paymentMode;

  /// Offline bookings only: cash/UPI amount the owner collected.
  final int? amountCollectedPaise;

  /// Session + add-ons (the part the owner earns from and the refund applies to).
  int get baseAmountPaise => sessionPricePaise + addonsPaise;

  /// Holds the session (counts for availability).
  bool get blocksSession =>
      status == BookingStatus.pendingPayment ||
      status == BookingStatus.confirmed;

  bool get isUpcomingActive => blocksSession;

  Booking copyWith({
    BookingStatus? status,
    DateTime? cancelledAt,
    int? refundPaise,
    PaymentMode? paymentMode,
  }) =>
      Booking(
        id: id,
        groundId: groundId,
        groundName: groundName,
        teamId: teamId,
        teamName: teamName,
        bookedByUserId: bookedByUserId,
        contactPhone: contactPhone,
        sessionTemplateId: sessionTemplateId,
        sessionName: sessionName,
        date: date,
        startAt: startAt,
        endAt: endAt,
        status: status ?? this.status,
        source: source,
        ballType: ballType,
        addons: addons,
        sessionPricePaise: sessionPricePaise,
        addonsPaise: addonsPaise,
        convenienceFeePaise: convenienceFeePaise,
        totalPaise: totalPaise,
        commissionPaise: commissionPaise,
        ownerAmountPaise: ownerAmountPaise,
        createdAt: createdAt,
        cancelledAt: cancelledAt ?? this.cancelledAt,
        refundPaise: refundPaise ?? this.refundPaise,
        paymentMode: paymentMode ?? this.paymentMode,
        amountCollectedPaise: amountCollectedPaise,
      );

  @override
  bool operator ==(Object other) => other is Booking && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
