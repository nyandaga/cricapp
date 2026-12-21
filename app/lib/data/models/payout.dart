enum PayoutStatus {
  paid('Paid'),
  pending('Pending');

  const PayoutStatus(this.label);
  final String label;
}

class Payout {
  const Payout({
    required this.id,
    required this.groundId,
    required this.periodStart,
    required this.periodEnd,
    required this.grossPaise,
    required this.commissionPaise,
    required this.netPaise,
    required this.status,
    required this.bookingIds,
    this.paidOn,
  });

  final String id;
  final String groundId;
  final DateTime periodStart;
  final DateTime periodEnd;
  final int grossPaise;
  final int commissionPaise;
  final int netPaise;
  final PayoutStatus status;
  final List<String> bookingIds;
  final DateTime? paidOn;
}
