import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/match_scoring.dart';
import '../../../data/models/playing_xi.dart';
import '../../../data/models/team.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';
import '../widgets/match_data.dart';

/// Overs, players and the toss.
class ScoringSetupScreen extends ConsumerWidget {
  const ScoringSetupScreen({
    super.key,
    required this.teamId,
    required this.fixtureId,
  });

  final String teamId;
  final String fixtureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(sessionProvider).user?.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Start scoring')),
      body: MatchData(
        teamId: teamId,
        fixtureId: fixtureId,
        builder: (team, fixture, scoring) {
          if (!team.canManage(userId) || scoring != null) {
            return const EmptyState(
              icon: Icons.lock_outline,
              title: 'Not available',
              message: 'This match cannot be set up for scoring.',
            );
          }
          final matchXi = ref.watch(matchXiProvider(fixtureId));
          final defaultXi = ref.watch(playingXiProvider(teamId));
          if (!matchXi.hasValue || !defaultXi.hasValue) {
            return const Center(child: CircularProgressIndicator());
          }
          return _Form(
            team: team,
            fixture: fixture,
            xi: matchXi.value ?? defaultXi.value!,
          );
        },
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.team, required this.fixture, required this.xi});

  final Team team;
  final Fixture fixture;
  final PlayingXi xi;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _overs = TextEditingController(
    text: widget.fixture.format == 'ODI' ? '50' : '20',
  );
  final _opponents = TextEditingController();
  late final Set<String> _playing = () {
    final starters = [
      for (final e in widget.xi.starters)
        if (widget.team.memberById(e.userId) != null) e.userId,
    ];
    return (starters.length >= 2
            ? starters
            : widget.team.members.take(11).map((m) => m.userId))
        .toSet();
  }();
  bool _weWonToss = true;
  bool _bat = true;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _overs.dispose();
    _opponents.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final overs = int.tryParse(_overs.text) ?? 0;
    setState(
      () => _error = overs < 1 || overs > 90
          ? 'Enter 1 to 90 overs.'
          : _playing.length < 2 || _playing.length > 11
          ? 'Pick 2 to 11 players.'
          : null,
    );
    if (_error != null) return;
    setState(() => _busy = true);
    final typed = [
      for (final n in _opponents.text.split(RegExp(r'[,\n]')))
        if (n.trim().isNotEmpty) n.trim(),
    ];
    // Both sides play the same number; unnamed opponents get numbers.
    final away = [
      for (var i = 0; i < _playing.length; i++)
        ScorePlayer(
          'opp-${i + 1}',
          i < typed.length ? typed[i] : 'Opponent ${i + 1}',
        ),
    ];
    final team = widget.team;
    await ref
        .read(appActionsProvider)
        .saveScoring(
          MatchScoring(
            fixtureId: widget.fixture.id,
            overs: overs,
            home: [
              for (final m in team.members)
                if (_playing.contains(m.userId))
                  ScorePlayer(m.userId, m.name,
                      leftHanded: m.battingStyle.startsWith('Left')),
            ],
            away: away,
            homeWonToss: _weWonToss,
            tossWinnerBats: _bat,
          ),
          homeName: team.name,
          awayName: widget.fixture.opponent,
        );
    if (mounted) {
      context.pushReplacement(AppRoutes.scorer(team.id, widget.fixture.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final team = widget.team;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          key: const Key('setup-overs'),
          controller: _overs,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Overs per side'),
        ),
        const SectionHeader('Toss'),
        const Text('Won by'),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              key: const Key('toss-us'),
              label: Text(team.name),
              selected: _weWonToss,
              onSelected: (_) => setState(() => _weWonToss = true),
            ),
            ChoiceChip(
              key: const Key('toss-them'),
              label: Text(widget.fixture.opponent),
              selected: !_weWonToss,
              onSelected: (_) => setState(() => _weWonToss = false),
            ),
          ],
        ),
        const Text('Chose to'),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              key: const Key('toss-bat'),
              label: const Text('Bat'),
              selected: _bat,
              onSelected: (_) => setState(() => _bat = true),
            ),
            ChoiceChip(
              key: const Key('toss-bowl'),
              label: const Text('Bowl'),
              selected: !_bat,
              onSelected: (_) => setState(() => _bat = false),
            ),
          ],
        ),
        SectionHeader('${team.name} (${_playing.length} playing)'),
        Wrap(
          spacing: 8,
          children: [
            for (final m in team.members)
              FilterChip(
                key: Key('play-${m.userId}'),
                label: Text(m.name),
                selected: _playing.contains(m.userId),
                onSelected: (on) => setState(
                  () => on ? _playing.add(m.userId) : _playing.remove(m.userId),
                ),
              ),
          ],
        ),
        SectionHeader('${widget.fixture.opponent} players'),
        TextField(
          key: const Key('setup-opponents'),
          controller: _opponents,
          minLines: 3,
          maxLines: 6,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'One name per line. Leave blank to number them.',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'When the match finishes, its figures replace any typed in for it.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 8),
        FilledButton(
          key: const Key('setup-start'),
          onPressed: _busy ? null : _start,
          child: const Text('Start match'),
        ),
      ],
    );
  }
}
