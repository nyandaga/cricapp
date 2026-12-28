import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/picture.dart';
import '../../../data/models/team.dart';
import '../../../domain/team_rules.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/image_provider.dart';
import '../../../providers/session_provider.dart';
import '../widgets/team_identity.dart';

/// Create a team, or edit one when [teamId] is given.
class TeamFormScreen extends ConsumerWidget {
  const TeamFormScreen({super.key, this.teamId});

  final String? teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = teamId;
    return Scaffold(
      appBar: AppBar(title: Text(id == null ? 'Create team' : 'Edit team')),
      body: id == null
          ? const _Form()
          : AsyncValueView(
              value: ref.watch(teamProvider(id)),
              onRetry: () => ref.invalidate(teamProvider(id)),
              data: (team) => _Form(team: team),
            ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({this.team});

  final Team? team;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _name = TextEditingController(text: widget.team?.name);
  late final _short = TextEditingController(text: widget.team?.shortName);
  late final _upi = TextEditingController(text: widget.team?.upiId);
  late final _payee = TextEditingController(text: widget.team?.upiPayeeName);
  late String? _area =
      (widget.team?.homeArea ?? '').isEmpty ? null : widget.team!.homeArea;
  late String? _logo = widget.team?.logoPath;
  late int _colour = widget.team?.colour ?? Team.defaultColour;
  late int _accent = widget.team?.accent ?? Team.defaultAccent;
  String? _nameError;
  String? _upiError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _short.dispose();
    _upi.dispose();
    _payee.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final colourOf = ref.read(logoColourProvider);
    final path = await choosePicture(context, ref);
    if (path == null) return;
    final colour = await colourOf(path);
    if (!mounted) return;
    setState(() {
      _logo = path;
      _colour = colour ?? _colour;
    });
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final upi = _upi.text.trim();
    setState(() {
      _nameError =
          name.length < 3 ? 'Enter a team name (at least 3 characters)' : null;
      _upiError = upi.isNotEmpty && !isValidUpiId(upi)
          ? 'That does not look like a UPI ID (e.g. name@bank)'
          : null;
    });
    if (_nameError != null || _upiError != null) return;
    setState(() => _busy = true);

    final user = ref.read(sessionProvider).user!;
    final short = _short.text.trim().toUpperCase();
    final payee = _payee.text.trim();
    final payeeName = payee.isEmpty && upi.isNotEmpty ? user.name : payee;
    final existing = widget.team;
    if (existing == null) {
      final actions = ref.read(appActionsProvider);
      var team = await actions.createTeam(
            name: name,
            homeArea: _area ?? '',
            captainId: user.id,
            captainName: user.name,
            captainPhone: user.phone,
            shortName: short,
            upiId: upi,
            upiPayeeName: payeeName,
          );
      team = await actions.updateTeam(
          team.copyWith(logoPath: _logo, colour: _colour, accent: _accent));
      if (!mounted) return;
      context.pushReplacement(AppRoutes.team(team.id));
    } else {
      await ref.read(appActionsProvider).updateTeam(existing.copyWith(
            name: name,
            homeArea: _area ?? '',
            shortName: short.isEmpty ? suggestShortName(name) : short,
            upiId: upi,
            upiPayeeName: payeeName,
            logoPath: _logo,
            colour: _colour,
            accent: _accent,
          ));
      if (!mounted) return;
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(areasProvider).asData?.value ?? const [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          key: const Key('team-name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Team name',
            hintText: 'e.g. Madhapur Mavericks',
            errorText: _nameError,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('team-short-name'),
          controller: _short,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(4)],
          decoration: const InputDecoration(labelText: 'Short name (optional)'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: areas.any((a) => a.name == _area) ? _area : null,
          // Rebuild once the areas arrive so the current value shows.
          key: ValueKey('area-${areas.length}'),
          decoration: const InputDecoration(labelText: 'Home area (optional)'),
          items: [
            for (final a in areas)
              DropdownMenuItem(value: a.name, child: Text(a.name)),
          ],
          onChanged: (v) => _area = v,
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('team-upi'),
          controller: _upi,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: "Treasurer's UPI ID (optional)",
            helperText: 'Players pay match fees to this ID.',
            errorText: _upiError,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('team-payee'),
          controller: _payee,
          textCapitalization: TextCapitalization.words,
          decoration:
              const InputDecoration(labelText: 'Name on the UPI account'),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            RoundPicture(path: _logo, fallback: _name.text, radius: 28),
            const SizedBox(width: 12),
            TextButton.icon(
              key: const Key('team-logo'),
              onPressed: _pickLogo,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_logo == null ? 'Add team logo' : 'Change logo'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ColourRow(
          name: 'colour',
          label: 'Team colour',
          selected: _colour,
          onSelected: (c) => setState(() => _colour = c),
        ),
        const SizedBox(height: 12),
        ColourRow(
          name: 'accent',
          label: 'Accent colour',
          selected: _accent,
          onSelected: (c) => setState(() => _accent = c),
        ),
        const SizedBox(height: 16),
        if (widget.team == null) ...[
          Text('You will be the captain. Invite players after creating the team.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
        ],
        FilledButton(
          key: const Key('create-team-submit'),
          onPressed: _busy ? null : _submit,
          child: Text(widget.team == null ? 'Create team' : 'Save changes'),
        ),
      ],
    );
  }
}
