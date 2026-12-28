import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/picture.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/player_profile.dart';
import '../../../data/models/team.dart';
import '../../../data/models/team_member.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';

class ProfileEditScreen extends ConsumerWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('My details')),
      body: AsyncValueView(
        value: ref.watch(myProfileProvider),
        onRetry: () => ref.invalidate(myProfileProvider),
        data: (profile) => AsyncValueView(
          value: ref.watch(myTeamsProvider),
          onRetry: () => ref.invalidate(myTeamsProvider),
          data: (teams) => _Form(profile: profile, teams: teams),
        ),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.profile, required this.teams});

  final PlayerProfile profile;
  final List<Team> teams;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _age =
      TextEditingController(text: widget.profile.age?.toString() ?? '');
  late PlayerRole _role = widget.profile.role;
  late String _batting = widget.profile.battingStyle;
  late String _bowling = widget.profile.bowlingStyle;
  late String? _photo = widget.profile.photoPath;
  late String? _teamId = widget.teams.any(
          (t) => t.id == widget.profile.primaryTeamId)
      ? widget.profile.primaryTeamId
      : null;
  String? _nameError;
  String? _ageError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final ageText = _age.text.trim();
    final age = int.tryParse(ageText);
    setState(() {
      _nameError = name.length < 2 ? 'Enter your name' : null;
      _ageError = ageText.isNotEmpty && (age == null || age < 5 || age > 90)
          ? 'Enter an age from 5 to 90'
          : null;
    });
    if (_nameError != null || _ageError != null) return;
    setState(() => _busy = true);
    await ref.read(appActionsProvider).saveProfile(PlayerProfile(
          userId: widget.profile.userId,
          name: name,
          age: age,
          role: _role,
          battingStyle: _batting,
          bowlingStyle: _bowling,
          photoPath: _photo,
          primaryTeamId: _teamId,
        ));
    if (mounted) context.pop();
  }

  DropdownButtonFormField<String> _styles(String key, String label,
          String value, List<String> options, ValueChanged<String> onChanged) =>
      DropdownButtonFormField<String>(
        key: Key(key),
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final o in {...options, value})
            DropdownMenuItem(
                value: o, child: Text(o.isEmpty ? 'Does not bowl' : o)),
        ],
        onChanged: (v) => onChanged(v!),
      );

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Column(
            children: [
              RoundPicture(path: _photo, fallback: _name.text, radius: 48),
              TextButton.icon(
                key: const Key('profile-photo'),
                onPressed: () async {
                  final path = await choosePicture(context, ref);
                  if (path != null && mounted) setState(() => _photo = path);
                },
                icon: const Icon(Icons.add_a_photo_outlined),
                label: Text(_photo == null ? 'Add photo' : 'Change photo'),
              ),
            ],
          ),
        ),
        gap,
        TextField(
          key: const Key('profile-name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration:
              InputDecoration(labelText: 'Name', errorText: _nameError),
        ),
        gap,
        TextField(
          key: const Key('profile-age'),
          controller: _age,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: 'Age', errorText: _ageError),
        ),
        gap,
        DropdownButtonFormField<PlayerRole>(
          key: const Key('profile-role'),
          initialValue: _role,
          decoration: const InputDecoration(labelText: 'Playing role'),
          items: [
            for (final r in PlayerRole.values)
              DropdownMenuItem(value: r, child: Text(r.label)),
          ],
          onChanged: (v) => _role = v!,
        ),
        gap,
        _styles('profile-batting', 'Batting style', _batting, battingStyles,
            (v) => _batting = v),
        gap,
        _styles('profile-bowling', 'Bowling style', _bowling, bowlingStyles,
            (v) => _bowling = v),
        const SectionHeader('My teams'),
        if (widget.teams.isEmpty)
          const Text('You are not in a team yet. Create or join one under Teams.')
        else ...[
          DropdownButtonFormField<String>(
            key: const Key('profile-primary-team'),
            initialValue: _teamId,
            decoration: const InputDecoration(
              labelText: 'Primary team',
              helperText: 'Its colours are used on your page.',
            ),
            items: [
              for (final t in widget.teams)
                DropdownMenuItem(value: t.id, child: Text(t.name)),
            ],
            onChanged: (v) => _teamId = v,
          ),
          for (final t in widget.teams)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: RoundPicture(
                  path: t.logoPath, fallback: t.name, radius: 18),
              title: Text(t.name),
              subtitle: Text([
                t.memberById(widget.profile.userId)!.role.label,
                if (t.memberById(widget.profile.userId)!.jersey case final j?)
                  'Jersey $j',
              ].join(' · ')),
              trailing: CircleAvatar(
                  radius: 10, backgroundColor: Color(t.colour)),
            ),
        ],
        gap,
        FilledButton(
          key: const Key('save-profile'),
          onPressed: _busy ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
