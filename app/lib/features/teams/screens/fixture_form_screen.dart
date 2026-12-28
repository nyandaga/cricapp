import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/ground.dart';
import '../../../data/models/team_ground.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';

/// New match, optionally prefilled from the ground booking [bookingId].
class FixtureFormScreen extends ConsumerWidget {
  const FixtureFormScreen({super.key, required this.teamId, this.bookingId});

  final String teamId;
  final String? bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grounds = ref.watch(groundsProvider);
    // Saved grounds join the venue list once they load.
    final saved =
        ref.watch(teamGroundsProvider(teamId)).asData?.value ?? const [];
    final id = bookingId;
    return Scaffold(
      appBar: AppBar(title: const Text('Add match')),
      body: AsyncValueView(
        value: grounds,
        onRetry: () => ref.invalidate(groundsProvider),
        data: (list) => id == null
            ? _Form(teamId: teamId, grounds: list, saved: saved)
            : AsyncValueView(
                value: ref.watch(bookingProvider(id)),
                onRetry: () => ref.invalidate(bookingProvider(id)),
                data: (b) => _Form(
                    teamId: teamId, grounds: list, saved: saved, booking: b),
              ),
      ),
    );
  }
}

/// A place the match can be at.
class _Venue {
  const _Venue(this.id, this.name, this.address, this.mapLink);
  final String id;
  final String name;
  final String address;
  final String mapLink;
}

const _otherVenue = 'other';
const _formats = ['T20', '25 overs', '30 overs', '40 overs'];

class _Form extends ConsumerStatefulWidget {
  const _Form({
    required this.teamId,
    required this.grounds,
    required this.saved,
    this.booking,
  });

  final String teamId;
  final List<Ground> grounds;
  final List<TeamGround> saved;
  final Booking? booking;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _opponent = TextEditingController();
  final _other = TextEditingController();
  final _fee = TextEditingController();
  late DateTime _startAt = widget.booking?.startAt ?? _nextSunday();
  late String? _venueId = widget.booking?.groundId;
  String _format = _formats.first;
  bool _home = true;
  bool _confirmed = true;
  String? _opponentError;
  String? _venueError;
  bool _busy = false;

  DateTime _nextSunday() {
    final today = dateOnly(ref.read(nowProvider));
    final days = DateTime.sunday - today.weekday;
    final d = today.add(Duration(days: days == 0 ? 7 : days));
    return DateTime(d.year, d.month, d.day, 7);
  }

  @override
  void dispose() {
    _opponent.dispose();
    _other.dispose();
    _fee.dispose();
    super.dispose();
  }

  List<_Venue> get _venues => [
        for (final g in widget.saved)
          _Venue(g.id, g.name, g.address, g.mapLink),
        for (final g in widget.grounds)
          _Venue(g.id, g.name, g.address,
              'https://www.google.com/maps/search/?api=1&query=${g.lat},${g.lng}'),
      ];

  Future<void> _pickDate() async {
    final today = dateOnly(ref.read(nowProvider));
    final d = await showDatePicker(
      context: context,
      initialDate: _startAt.isBefore(today) ? today : _startAt,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (d == null || !mounted) return;
    setState(() => _startAt =
        DateTime(d.year, d.month, d.day, _startAt.hour, _startAt.minute));
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(_startAt));
    if (t == null || !mounted) return;
    setState(() => _startAt = DateTime(
        _startAt.year, _startAt.month, _startAt.day, t.hour, t.minute));
  }

  Future<void> _save() async {
    final opponent = _opponent.text.trim();
    final venue = _venues.where((v) => v.id == _venueId).firstOrNull;
    final venueName = venue?.name ?? _other.text.trim();
    setState(() {
      _opponentError = opponent.isEmpty ? 'Enter the opponent' : null;
      _venueError = venueName.isEmpty ? 'Choose or enter a venue' : null;
    });
    if (_opponentError != null || _venueError != null) return;
    setState(() => _busy = true);
    final saved = await ref.read(appActionsProvider).addFixture(Fixture(
          id: '',
          teamId: widget.teamId,
          opponent: opponent,
          startAt: _startAt,
          venueName: venueName,
          venueAddress: venue?.address ?? '',
          mapLink: venue?.mapLink ?? '',
          venueId: venue?.id,
          format: _format,
          feePaise: rupees(int.tryParse(_fee.text) ?? 0),
          isHome: _home,
          status:
              _confirmed ? FixtureStatus.confirmed : FixtureStatus.pending,
          bookingId: widget.booking?.id,
        ));
    if (!mounted) return;
    context.pushReplacement(AppRoutes.match(widget.teamId, saved.id));
  }

  @override
  Widget build(BuildContext context) {
    final venues = _venues;
    final fromBooking = widget.booking != null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          key: const Key('match-opponent'),
          controller: _opponent,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
              labelText: 'Opponent', errorText: _opponentError),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('match-date'),
                // The booking fixes the date, time and venue.
                onPressed: fromBooking ? null : _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(formatDay(_startAt)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('match-time'),
                onPressed: fromBooking ? null : _pickTime,
                icon: const Icon(Icons.schedule),
                label: Text(
                    formatMinutes(_startAt.hour * 60 + _startAt.minute)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: const Key('match-venue'),
          isExpanded: true,
          initialValue: venues.any((v) => v.id == _venueId) ? _venueId : null,
          decoration:
              InputDecoration(labelText: 'Venue', errorText: _venueError),
          items: [
            for (final v in venues)
              DropdownMenuItem(value: v.id, child: Text(v.name)),
            const DropdownMenuItem(
                value: _otherVenue, child: Text('Somewhere else')),
          ],
          onChanged:
              fromBooking ? null : (v) => setState(() => _venueId = v),
        ),
        if (_venueId == _otherVenue) ...[
          const SizedBox(height: 16),
          TextField(
            key: const Key('match-venue-name'),
            controller: _other,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Venue name'),
          ),
        ],
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _format,
          decoration: const InputDecoration(labelText: 'Format'),
          items: [
            for (final f in _formats)
              DropdownMenuItem(value: f, child: Text(f)),
          ],
          onChanged: (v) => _format = v ?? _format,
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('match-fee'),
          controller: _fee,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(5),
          ],
          decoration: const InputDecoration(
              labelText: 'Fee per player (optional)', prefixText: '₹ '),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Home match'),
          value: _home,
          onChanged: (v) => setState(() => _home = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Opponent has confirmed'),
          value: _confirmed,
          onChanged: (v) => setState(() => _confirmed = v),
        ),
        const SizedBox(height: 8),
        FilledButton(
          key: const Key('match-save'),
          onPressed: _busy ? null : _save,
          child: const Text('Save match'),
        ),
      ],
    );
  }
}
