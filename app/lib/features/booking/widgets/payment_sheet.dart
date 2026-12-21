import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../../../data/models/booking.dart';

/// Fake payment sheet. [onPay] returns an error message, or null on success.
class PaymentSheet extends StatefulWidget {
  const PaymentSheet({
    super.key,
    required this.totalPaise,
    required this.onPay,
    this.initialMethod = PaymentMode.upi,
    this.initialSimulateFailure = false,
  });

  final int totalPaise;
  final Future<String?> Function(PaymentMode method, bool simulateFailure) onPay;
  final PaymentMode initialMethod;
  final bool initialSimulateFailure;

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet> {
  late PaymentMode _method = widget.initialMethod;
  late bool _fail = widget.initialSimulateFailure;
  bool _paying = false;

  Future<void> _pay() async {
    setState(() => _paying = true);
    final error = await widget.onPay(_method, _fail);
    if (!mounted) return;
    Navigator.of(context).pop(error ?? true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_paying,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pay ${formatPaise(widget.totalPaise)}',
                  style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('Secure payment (simulated in this prototype)',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              RadioGroup<PaymentMode>(
                groupValue: _method,
                onChanged: (v) {
                  if (!_paying && v != null) setState(() => _method = v);
                },
                child: Column(
                  children: [
                    for (final m in const [PaymentMode.upi, PaymentMode.card])
                      RadioListTile<PaymentMode>(
                        key: Key('pay-method-${m.name}'),
                        contentPadding: EdgeInsets.zero,
                        value: m,
                        title: Text(m == PaymentMode.upi
                            ? 'UPI (GPay, PhonePe, Paytm)'
                            : 'Credit / debit card'),
                        secondary: Icon(m == PaymentMode.upi
                            ? Icons.qr_code_2
                            : Icons.credit_card),
                      ),
                  ],
                ),
              ),
              Material(
                color: AppColors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  key: const Key('simulate-failure'),
                  dense: true,
                  title: const Text('Simulate failure'),
                  subtitle: const Text('Prototype only'),
                  value: _fail,
                  onChanged: _paying ? null : (v) => setState(() => _fail = v),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('pay-now'),
                onPressed: _paying ? null : _pay,
                child: _paying
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white)),
                          SizedBox(width: 12),
                          Text('Processing payment…'),
                        ],
                      )
                    : Text('Pay ${formatPaise(widget.totalPaise)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
