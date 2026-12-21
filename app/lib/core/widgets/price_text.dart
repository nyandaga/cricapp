import 'package:material_ui/material_ui.dart';

import '../utils/money.dart';

/// Shows integer paise as rupees ("₹6,500"), optionally with a suffix.
class PriceText extends StatelessWidget {
  const PriceText(this.paise, {super.key, this.style, this.suffix});

  final int paise;
  final TextStyle? style;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Text(
      suffix == null ? formatPaise(paise) : '${formatPaise(paise)}$suffix',
      style: style,
    );
  }
}
