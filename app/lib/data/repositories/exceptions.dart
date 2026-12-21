class SlotUnavailableException implements Exception {
  const SlotUnavailableException([this.message = 'That session was just taken.']);
  final String message;
  @override
  String toString() => message;
}

class PaymentFailedException implements Exception {
  const PaymentFailedException([this.message = 'Payment failed. Please try again.']);
  final String message;
  @override
  String toString() => message;
}

class RuleViolationException implements Exception {
  const RuleViolationException(this.message);
  final String message;
  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  const NotFoundException(this.what);
  final String what;
  @override
  String toString() => '$what not found';
}
