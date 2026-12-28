import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/match_performance.dart';
import '../../../domain/stats.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';

/// Enter one player's figures for a match.
class FiguresScreen extends ConsumerWidget {
  const FiguresScreen({
    super.key,
    required this.teamId,
    required this.fixtureId,
    required this.userId,
  });

  final String teamId;
  final String fixtureId;
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(sessionProvider).user?.id;
    final now = ref.watch(nowProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Match figures')),
      body: AsyncValueView(
        value: ref.watch(teamProvider(teamId)),
        onRetry: () => ref.invalidate(teamProvider(teamId)),
        data: (team) => AsyncValueView(
          value: ref.watch(fixtureProvider(fixtureId)),
          onRetry: () => ref.invalidate(fixtureProvider(fixtureId)),
          data: (fixture) => AsyncValueView(
            value: ref.watch(matchPerformancesProvider(fixtureId)),
            onRetry: () =>
                ref.invalidate(matchPerformancesProvider(fixtureId)),
            data: (saved) {
              final member = team.memberById(userId);
              if (member == null ||
                  !canRecordFigures(fixture, now) ||
                  (userId != me && !team.canManage(me))) {
                return const EmptyState(
                  icon: Icons.lock_outline,
                  title: 'Not available',
                  message: 'These figures cannot be entered.',
                );
              }
              MatchPerformance? existing;
              for (final p in saved) {
                if (p.userId == userId) existing = p;
              }
              return _Form(
                title: '${member.name} · vs ${fixture.opponent}',
                initial: existing ??
                    MatchPerformance(fixtureId: fixtureId, userId: userId),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.title, required this.initial});

  final String title;
  final MatchPerformance initial;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final MatchPerformance _p = widget.initial;
  late bool _batted = _p.batted;
  late bool _notOut = _p.notOut;

  static TextEditingController _number(int v) =>
      TextEditingController(text: v == 0 ? '' : '$v');

  late final _runs = _number(_p.runs);
  late final _balls = _number(_p.ballsFaced);
  late final _fours = _number(_p.fours);
  late final _sixes = _number(_p.sixes);
  late final _overs = TextEditingController(
      text: _p.bowled ? formatOvers(_p.ballsBowled) : '');
  late final _maidens = _number(_p.maidens);
  late final _conceded = _number(_p.runsConceded);
  late final _wickets = _number(_p.wickets);
  late final _catches = _number(_p.catches);
  late final _stumpings = _number(_p.stumpings);
  late final _runOuts = _number(_p.runOuts);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [
      _runs, _balls, _fours, _sixes, _overs, _maidens, _conceded, //
      _wickets, _catches, _stumpings, _runOuts,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    int n(TextEditingController c) => int.tryParse(c.text) ?? 0;
    final overs = parseOvers(_overs.text);
    final figures = MatchPerformance(
      fixtureId: _p.fixtureId,
      userId: _p.userId,
      batted: _batted,
      notOut: _batted && _notOut,
      runs: _batted ? n(_runs) : 0,
      ballsFaced: _batted ? n(_balls) : 0,
      fours: _batted ? n(_fours) : 0,
      sixes: _batted ? n(_sixes) : 0,
      ballsBowled: overs ?? 0,
      maidens: n(_maidens),
      runsConceded: n(_conceded),
      wickets: n(_wickets),
      catches: n(_catches),
      stumpings: n(_stumpings),
      runOuts: n(_runOuts),
    );
    final error = overs == null
        ? 'Enter overs like 4 or 3.4.'
        : performanceError(figures);
    setState(() => _error = error);
    if (error != null) return;
    setState(() => _busy = true);
    await ref.read(appActionsProvider).savePerformance(figures);
    if (mounted) context.pop();
  }

  Widget _field(String key, String label, TextEditingController c,
          {bool decimal = false}) =>
      FractionallySizedBox(
        widthFactor: 0.48,
        child: TextField(
          key: Key('fig-$key'),
          controller: c,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
                RegExp(decimal ? r'[0-9.]' : r'[0-9]')),
            LengthLimitingTextInputFormatter(5),
          ],
          decoration: InputDecoration(labelText: label),
        ),
      );

  Widget _fields(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 12, children: children);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
        const SectionHeader('Batting'),
        SwitchListTile(
          key: const Key('fig-batted'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Batted'),
          value: _batted,
          onChanged: (v) => setState(() => _batted = v),
        ),
        if (_batted) ...[
          _fields([
            _field('runs', 'Runs', _runs),
            _field('balls', 'Balls faced', _balls),
            _field('fours', 'Fours', _fours),
            _field('sixes', 'Sixes', _sixes),
          ]),
          SwitchListTile(
            key: const Key('fig-not-out'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Not out'),
            value: _notOut,
            onChanged: (v) => setState(() => _notOut = v),
          ),
        ],
        const SectionHeader('Bowling'),
        _fields([
          _field('overs', 'Overs', _overs, decimal: true),
          _field('maidens', 'Maidens', _maidens),
          _field('conceded', 'Runs given', _conceded),
          _field('wickets', 'Wickets', _wickets),
        ]),
        const SectionHeader('Fielding'),
        _fields([
          _field('catches', 'Catches', _catches),
          _field('stumpings', 'Stumpings', _stumpings),
          _field('runouts', 'Run outs', _runOuts),
        ]),
        const SizedBox(height: 16),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        FilledButton(
          key: const Key('save-figures'),
          onPressed: _busy ? null : _save,
          child: const Text('Save figures'),
        ),
      ],
    );
  }
}
