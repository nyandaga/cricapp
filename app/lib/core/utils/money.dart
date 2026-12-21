import 'package:intl/intl.dart';

final NumberFormat _inr = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);
final NumberFormat _inrPrecise = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

/// Formats integer paise as rupees, e.g. 650000 -> "₹6,500".
/// Amounts with a paise part show two decimals ("₹1,234.50").
String formatPaise(int paise) {
  if (paise % 100 == 0) return _inr.format(paise ~/ 100);
  return _inrPrecise.format(paise / 100);
}

/// Rupees to paise.
int rupees(int r) => r * 100;
