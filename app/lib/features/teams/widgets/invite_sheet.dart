import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/models/team_member.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../providers/actions_provider.dart';

/// Bottom sheet to invite a player by name and phone.
class InviteSheet extends ConsumerStatefulWidget {
  const InviteSheet({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<InviteSheet> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _jersey = TextEditingController();
  PlayerRole _role = PlayerRole.bat;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _jersey.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter the player\'s name');
      return;
    }
    if (!RegExp(r'^\d{10}$').hasMatch(_phone.text.trim())) {
      setState(() => _error = 'Enter a valid 10-digit mobile number');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(appActionsProvider).addMember(
            widget.teamId,
            name: name,
            role: _role,
            phone: _phone.text.trim(),
            jersey: int.tryParse(_jersey.text),
          );
    } on RuleViolationException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 8, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Invite player', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('They get an SMS invite. Phone numbers are never shown to other players.',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              TextField(
                key: const Key('invite-name'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('invite-phone'),
                controller: _phone,
                keyboardType: TextInputType.number,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Mobile number', prefixText: '+91  ', counterText: ''),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('invite-jersey'),
                controller: _jersey,
                keyboardType: TextInputType.number,
                maxLength: 3,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Jersey number (optional)', counterText: ''),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final r in PlayerRole.values)
                    ChoiceChip(
                      label: Text(r.label),
                      selected: _role == r,
                      onSelected: (_) => setState(() => _role = r),
                    ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('invite-submit'),
                onPressed: _busy ? null : _invite,
                child: const Text('Send invite'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
