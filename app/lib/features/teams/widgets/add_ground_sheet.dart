import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/models/team_ground.dart';
import '../../../providers/actions_provider.dart';

class AddGroundSheet extends ConsumerStatefulWidget {
  const AddGroundSheet({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<AddGroundSheet> createState() => _AddGroundSheetState();
}

class _AddGroundSheetState extends ConsumerState<AddGroundSheet> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _link = TextEditingController();
  final _notes = TextEditingController();
  String? _nameError;
  String? _addressError;
  String? _linkError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _link.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final address = _address.text.trim();
    final link = _link.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Enter the ground name' : null;
      _addressError = address.isEmpty ? 'Enter the address' : null;
      _linkError = link.isNotEmpty && !RegExp(r'^https?://\S+$').hasMatch(link)
          ? 'Paste a link starting with https://'
          : null;
    });
    if (_nameError != null || _addressError != null || _linkError != null) {
      return;
    }
    setState(() => _busy = true);
    await ref.read(appActionsProvider).addTeamGround(TeamGround(
          id: '',
          teamId: widget.teamId,
          name: name,
          address: address,
          mapLink: link,
          notes: _notes.text.trim(),
        ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    Widget field(String key, TextEditingController c, String label,
            {String? error, TextInputType? type, int lines = 1}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            key: Key(key),
            controller: c,
            keyboardType: type,
            minLines: 1,
            maxLines: lines,
            textCapitalization: type == TextInputType.url
                ? TextCapitalization.none
                : TextCapitalization.sentences,
            decoration: InputDecoration(labelText: label, errorText: error),
          ),
        );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add ground',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              field('ground-name', _name, 'Ground name', error: _nameError),
              field('ground-address', _address, 'Address',
                  error: _addressError, lines: 3),
              field('ground-link', _link, 'Map link (optional)',
                  error: _linkError, type: TextInputType.url),
              field('ground-notes', _notes, 'Notes: parking, gate (optional)',
                  lines: 3),
              FilledButton(
                key: const Key('ground-save'),
                onPressed: _busy ? null : _save,
                child: const Text('Save ground'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
