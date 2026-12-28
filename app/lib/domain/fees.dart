import '../data/models/fee_due.dart';

class FeeTotals {
  const FeeTotals(this.collectedPaise, this.outstandingPaise, this.dueCount);
  final int collectedPaise;
  final int outstandingPaise;
  final int dueCount;
}

FeeTotals feeTotals(Iterable<FeeDue> dues) {
  var collected = 0, outstanding = 0, count = 0;
  for (final d in dues) {
    if (d.isPaid) {
      collected += d.amountPaise;
    } else {
      outstanding += d.amountPaise;
      count++;
    }
  }
  return FeeTotals(collected, outstanding, count);
}
