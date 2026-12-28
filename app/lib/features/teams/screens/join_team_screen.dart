import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/session_provider.dart';

class JoinTeamScreen extends ConsumerStatefulWidget {
  const JoinTeamScreen({super.key});

  @override
  ConsumerState<JoinTeamScreen> createState() => _JoinTeamScreenState();
}

class _JoinTeamScreenState extends ConsumerState<JoinTeamScreen> {
  final _code = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_code.text.trim().length != 6) {
      setState(() => _error = 'Enter the 6-character code');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final user = ref.read(sessionProvider).user!;
    try {
      final team = await ref.read(appActionsProvider).joinTeam(
            _code.text,
            userId: user.id,
            name: user.name,
            phone: user.phone,
          );
      if (!mounted) return;
      context.pushReplacement(AppRoutes.team(team.id));
    } on RuleViolationException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join a team')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Enter the join code your captain shared with you.'),
          const SizedBox(height: 16),
          TextField(
            key: const Key('join-code'),
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            inputFormatters: [LengthLimitingTextInputFormatter(6)],
            decoration:
                InputDecoration(labelText: 'Join code', errorText: _error),
            onSubmitted: (_) => _join(),
          ),
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('join-submit'),
            onPressed: _busy ? null : _join,
            child: const Text('Join team'),
          ),
        ],
      ),
    );
  }
}
