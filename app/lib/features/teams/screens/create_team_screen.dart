import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';

class CreateTeamScreen extends ConsumerStatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  ConsumerState<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends ConsumerState<CreateTeamScreen> {
  final _name = TextEditingController();
  String? _area;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.length < 3) {
      setState(() => _error = 'Enter a team name (at least 3 characters)');
      return;
    }
    final user = ref.read(sessionProvider).user!;
    setState(() {
      _busy = true;
      _error = null;
    });
    final team = await ref.read(appActionsProvider).createTeam(
          name: name,
          homeArea: _area ?? '',
          captainId: user.id,
          captainName: user.name,
        );
    if (!mounted) return;
    context.pushReplacement(AppRoutes.team(team.id));
  }

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(areasProvider).asData?.value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Create team')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const Key('team-name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Team name',
              hintText: 'e.g. Madhapur Mavericks',
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _area,
            decoration: const InputDecoration(labelText: 'Home area (optional)'),
            items: [
              for (final a in areas)
                DropdownMenuItem(value: a.name, child: Text(a.name)),
            ],
            onChanged: (v) => setState(() => _area = v),
          ),
          const SizedBox(height: 8),
          Text('You will be the captain. Invite players after creating the team.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('create-team-submit'),
            onPressed: _busy ? null : _create,
            child: const Text('Create team'),
          ),
        ],
      ),
    );
  }
}
