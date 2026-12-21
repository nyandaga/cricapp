import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/business_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../domain/availability.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/booking_flow_providers.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/owner_providers.dart';
import '../../../providers/session_provider.dart';
import '../../booking/widgets/date_strip.dart';

class ManualBookingScreen extends ConsumerStatefulWidget {
  const ManualBookingScreen({super.key, this.initialDate, this.initialSessionId});

  /// Optional prefill from the calendar (query parameters).
  final DateTime? initialDate;
  final String? initialSessionId;

  @override
  ConsumerState<ManualBookingScreen> createState() => _State();
}

class _State extends ConsumerState<ManualBookingScreen> {
  final _team = TextEditingController();
  final _phone = TextEditingController();
  final _amount = TextEditingController();
  DateTime? _date;
  String? _sessionId;
  PaymentMode _mode = PaymentMode.cash;
  bool _amountEdited = false;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate;
    _sessionId = widget.initialSessionId;
  }

  @override
  void dispose() {
    _team.dispose();
    _phone.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(GroundSchedule s) async {
    final team = _team.text.trim();
    final phone = _phone.text.trim();
    final amountRupees = int.tryParse(_amount.text.trim());
    String? error;
    if (team.isEmpty) {
      error = 'Enter the team name';
    } else if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      error = 'Enter a valid 10-digit contact number';
    } else if (_sessionId == null) {
      error = 'Choose a session';
    } else if (amountRupees == null || amountRupees < 0) {
      error = 'Enter the amount collected in rupees';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = ref.read(sessionProvider).user;
      final booking = await ref.read(appActionsProvider).createManualBooking(
            ManualBookingRequest(
              groundId: s.ground.id,
              sessionTemplateId: _sessionId!,
              date: _date!,
              teamName: team,
              contactPhone: phone,
              amountCollectedPaise: rupees(amountRupees!),
              paymentMode: _mode,
              ownerId: owner?.id ?? s.ground.ownerId,
            ),
          );
      if (!mounted) return;
      context.pushReplacement(AppRoutes.ownerBooking(booking.id));
    } on SlotUnavailableException catch (e) {
      setState(() {
        _error = e.message;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(ownerScheduleProvider);
    final now = ref.watch(nowProvider);
    final today = dateOnly(now);
    final theme = Theme.of(context);
    final dates = [
      for (var i = 0; i < BusinessConfig.bookingWindowDays; i++)
        today.add(Duration(days: i)),
    ];
    final date = _date ?? today;

    return Scaffold(
      appBar: AppBar(title: const Text('Offline booking')),
      body: AsyncValueView(
        value: schedule,
        onRetry: () => ref.invalidate(ownerScheduleProvider),
        data: (s) {
          final sessions = s.sortedTemplates
              .map((t) => (t, s.slot(t, date, now)))
              .where((e) => e.$2.status != SlotStatus.notOffered)
              .toList();
          // Default the amount to the session price until the owner edits it.
          if (_sessionId != null && !_amountEdited) {
            final t = s.templateById(_sessionId!);
            if (t != null) {
              final text = '${s.priceFor(t, date) ~/ 100}';
              if (_amount.text != text) _amount.text = text;
            }
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('For bookings taken by phone or walk-in. No platform fee or commission.',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
              TextField(
                key: const Key('manual-team'),
                controller: _team,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Team name'),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('manual-phone'),
                controller: _phone,
                keyboardType: TextInputType.number,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Contact phone', prefixText: '+91  ', counterText: ''),
              ),
              const SizedBox(height: 16),
              Text('Date', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 76,
                child: DateStrip(
                  dates: dates,
                  selected: date,
                  onSelected: (d) => setState(() {
                    _date = d;
                    _sessionId = null;
                    _amountEdited = false;
                  }),
                ),
              ),
              const SizedBox(height: 16),
              Text('Session', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in sessions)
                    ChoiceChip(
                      key: Key('manual-session-${e.$1.name}'),
                      label: Text(
                          '${e.$1.name}${e.$2.isAvailable ? '' : ' (unavailable)'}'),
                      selected: _sessionId == e.$1.id,
                      onSelected: e.$2.isAvailable
                          ? (_) => setState(() {
                                _sessionId = e.$1.id;
                                _amountEdited = false;
                                _date ??= today;
                              })
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('manual-amount'),
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Amount collected', prefixText: '₹ '),
                onChanged: (_) => _amountEdited = true,
              ),
              const SizedBox(height: 12),
              SegmentedButton<PaymentMode>(
                segments: const [
                  ButtonSegment(value: PaymentMode.cash, label: Text('Cash')),
                  ButtonSegment(value: PaymentMode.upi, label: Text('UPI')),
                ],
                selected: {_mode},
                onSelectionChanged: (v) => setState(() => _mode = v.first),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_error!, style: TextStyle(color: theme.colorScheme.secondary)),
                ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('manual-save'),
                onPressed: _busy ? null : () => _save(s),
                child: const Text('Save booking'),
              ),
            ],
          );
        },
      ),
    );
  }
}
