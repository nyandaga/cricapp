import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/team.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';

/// Charge the squad, or the players available for a match.
class RaiseFeeScreen extends ConsumerWidget {
  const RaiseFeeScreen({super.key, required this.teamId, this.fixtureId});

  final String teamId;

  /// Preselects this match.
  final String? fixtureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Raise a fee')),
      body: AsyncValueView(
        value: ref.watch(teamProvider(teamId)),
        onRetry: () => ref.invalidate(teamProvider(teamId)),
        data: (team) => AsyncValueView(
          value: ref.watch(fixturesProvider(teamId)),
          onRetry: () => ref.invalidate(fixturesProvider(teamId)),
          data: (fixtures) => _Form(
              team: team, fixtures: fixtures, fixtureId: fixtureId),
        ),
      ),
    );
  }
}

const _wholeSquad = 'all';

class _Form extends ConsumerStatefulWidget {
  const _Form(
      {required this.team, required this.fixtures, this.fixtureId});

  final Team team;
  final List<Fixture> fixtures;
  final String? fixtureId;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _description = TextEditingController();
  final _amount = TextEditingController();
  late String _who = _wholeSquad;
  String? _descriptionError;
  String? _amountError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.fixtureId != null) _select(widget.fixtureId!);
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  Fixture? get _fixture =>
      widget.fixtures.where((f) => f.id == _who).firstOrNull;

  /// Choosing a match fills in its fee.
  void _select(String who) {
    _who = who;
    final f = _fixture;
    if (f == null) return;
    _description.text = 'Match fee vs ${f.opponent}';
    if (f.feePaise > 0) _amount.text = '${f.feePaise ~/ 100}';
  }

  Future<void> _submit() async {
    final description = _description.text.trim();
    final amount = int.tryParse(_amount.text) ?? 0;
    setState(() {
      _descriptionError =
          description.isEmpty ? 'Say what the fee is for' : null;
      _amountError = amount <= 0 ? 'Enter an amount' : null;
    });
    if (_descriptionError != null || _amountError != null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final fixture = _fixture;
    try {
      var members = widget.team.members;
      if (fixture != null) {
        final answers = await ref
            .read(availabilityProvider(fixture.id).future);
        members = [
          for (final m in members)
            if (answers[m.userId] == Rsvp.available) m
        ];
      }
      final created = members.isEmpty
          ? 0
          : await ref.read(appActionsProvider).raiseFee(
                teamId: widget.team.id,
                players: {for (final m in members) m.userId: m.name},
                description: description,
                amountPaise: rupees(amount),
                fixtureId: fixture?.id,
              );
      if (!mounted) return;
      if (created == 0) {
        setState(() => _busy = false);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(const SnackBar(
            content: Text('No one to charge: none available or all charged.')));
        return;
      }
      messenger.showSnackBar(SnackBar(
          content: Text('Raised ${formatPaise(rupees(amount))} '
              'for $created players')));
      context.pop();
    } on RuleViolationException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<String>(
          key: const Key('fee-who'),
          isExpanded: true,
          initialValue: _who,
          decoration: const InputDecoration(labelText: 'Who pays?'),
          items: [
            DropdownMenuItem(
                value: _wholeSquad,
                child: Text('Whole squad (${widget.team.members.length})')),
            for (final f in widget.fixtures)
              DropdownMenuItem(
                  value: f.id,
                  child: Text(
                      'Available vs ${f.opponent}, ${formatDay(f.startAt)}',
                      overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => _select(v ?? _wholeSquad)),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('fee-description'),
          controller: _description,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
              labelText: "What's it for?", errorText: _descriptionError),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('fee-amount'),
          controller: _amount,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: InputDecoration(
              labelText: 'Amount per player',
              prefixText: '₹ ',
              errorText: _amountError),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('fee-submit'),
          onPressed: _busy ? null : _submit,
          child: const Text('Raise fee'),
        ),
      ],
    );
  }
}
