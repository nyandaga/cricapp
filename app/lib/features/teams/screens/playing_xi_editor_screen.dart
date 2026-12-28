import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/playing_xi.dart';
import '../../../data/models/team.dart';
import '../../../data/models/team_member.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../domain/team_sheet.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';

class PlayingXiEditorScreen extends ConsumerWidget {
  const PlayingXiEditorScreen(
      {super.key, required this.teamId, this.fixtureId});

  final String teamId;

  /// Set to edit the XI for one match instead of the default.
  final String? fixtureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final team = ref.watch(teamProvider(teamId));
    final xi = ref.watch(playingXiProvider(teamId));
    final id = fixtureId;
    return Scaffold(
      appBar: AppBar(title: Text(id == null ? 'Playing XI' : 'Match XI')),
      body: AsyncValueView(
        value: team,
        onRetry: () => ref.invalidate(teamProvider(teamId)),
        data: (t) => AsyncValueView(
          value: xi,
          onRetry: () => ref.invalidate(playingXiProvider(teamId)),
          data: (x) => id == null
              ? _Editor(team: t, xi: x)
              : AsyncValueView(
                  value: ref.watch(matchXiProvider(id)),
                  onRetry: () => ref.invalidate(matchXiProvider(id)),
                  data: (saved) => AsyncValueView(
                    value: ref.watch(availabilityProvider(id)),
                    onRetry: () => ref.invalidate(availabilityProvider(id)),
                    data: (answers) => _Editor(
                      team: t,
                      xi: saved ?? draftMatchXi(x, id, answers),
                      answers: answers,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({required this.team, required this.xi, this.answers});

  final Team team;
  final PlayingXi xi;

  /// Replies for the match; null when editing the default XI.
  final Map<String, Rsvp>? answers;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late List<String> _starters;
  late List<String> _subs;
  String? _captain;
  String? _keeper;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final xi = widget.xi;
    _starters = xi.starters.map((e) => e.userId).toList();
    _subs = xi.substitutes.map((e) => e.userId).toList();
    for (final e in xi.entries) {
      if (e.isCaptain) _captain = e.userId;
      if (e.isKeeper) _keeper = e.userId;
    }
  }

  TeamMember _member(String id) => widget.team.memberById(id)!;

  List<String> get _bench {
    final ids = widget.team.members
        .map((m) => m.userId)
        .where((id) => !_starters.contains(id) && !_subs.contains(id))
        .toList();
    final answers = widget.answers;
    if (answers != null) {
      ids.sort((a, b) =>
          replyRank(answers[a]).compareTo(replyRank(answers[b])));
    }
    return ids;
  }

  /// Role, plus the reply when picking for a match.
  String _describe(TeamMember m) {
    final answers = widget.answers;
    if (answers == null) return m.primaryRole.label;
    return '${m.primaryRole.label} · ${answers[m.userId]?.label ?? 'No reply'}';
  }

  List<String> get _errors {
    final e = <String>[];
    if (_starters.length != 11) {
      e.add('Pick exactly 11 starters (currently ${_starters.length}).');
    }
    if (_subs.length > 4) e.add('At most 4 substitutes (currently ${_subs.length}).');
    if (_captain == null || !_starters.contains(_captain)) {
      e.add('Choose one captain from the starters.');
    }
    if (_keeper == null || !_starters.contains(_keeper)) {
      e.add('Choose one wicket-keeper from the starters.');
    }
    return e;
  }

  void _toStarters(String id) => setState(() {
        _subs.remove(id);
        _starters.add(id);
      });

  void _toSubs(String id) => setState(() {
        _starters.remove(id);
        if (_captain == id) _captain = null;
        if (_keeper == id) _keeper = null;
        _subs.add(id);
      });

  void _toBench(String id) => setState(() {
        _starters.remove(id);
        _subs.remove(id);
        if (_captain == id) _captain = null;
        if (_keeper == id) _keeper = null;
      });

  Future<void> _save() async {
    final entries = <PlayingXiEntry>[];
    for (var i = 0; i < _starters.length; i++) {
      entries.add(PlayingXiEntry(
        userId: _starters[i],
        battingOrder: i + 1,
        isCaptain: _starters[i] == _captain,
        isKeeper: _starters[i] == _keeper,
      ));
    }
    for (var i = 0; i < _subs.length; i++) {
      entries.add(PlayingXiEntry(
        userId: _subs[i],
        battingOrder: _starters.length + i + 1,
        isSubstitute: true,
      ));
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(appActionsProvider)
          .savePlayingXi(PlayingXi(
            teamId: widget.team.id,
            fixtureId: widget.xi.fixtureId,
            entries: entries,
          ));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Playing XI saved')));
      context.pop();
    } on RuleViolationException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errors = _errors;
    return Column(
      children: [
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            header: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Starting XI (${_starters.length}/11)',
                      style: theme.textTheme.titleMedium),
                  Text('Drag to set the batting order.', style: theme.textTheme.bodySmall),
                  if (errors.isNotEmpty)
                    Container(
                      key: const Key('xi-errors'),
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(12),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.red.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final e in errors)
                            Text('• $e', style: const TextStyle(color: AppColors.red)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            itemCount: _starters.length,
            onReorderItem: (oldIndex, newIndex) => setState(() {
              _starters.insert(newIndex, _starters.removeAt(oldIndex));
            }),
            itemBuilder: (context, i) {
              final id = _starters[i];
              final m = _member(id);
              return Card(
                key: ValueKey('starter-$id'),
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text('${i + 1}',
                            style: theme.textTheme.titleMedium),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.name, style: theme.textTheme.titleSmall),
                            Text(_describe(m), style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      _Toggle(
                        key: Key('captain-$id'),
                        label: 'C',
                        on: _captain == id,
                        color: AppColors.red,
                        onTap: () => setState(() => _captain = _captain == id ? null : id),
                      ),
                      const SizedBox(width: 4),
                      _Toggle(
                        key: Key('keeper-$id'),
                        label: 'WK',
                        on: _keeper == id,
                        color: AppColors.blue,
                        onTap: () => setState(() => _keeper = _keeper == id ? null : id),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (v) => v == 'sub' ? _toSubs(id) : _toBench(id),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'sub', child: Text('Move to substitutes')),
                          PopupMenuItem(value: 'bench', child: Text('Remove from squad list')),
                        ],
                      ),
                      const SizedBox(width: 24),
                    ],
                  ),
                ),
              );
            },
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Substitutes (${_subs.length}/4)',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (_subs.isEmpty)
                  Text('No substitutes.', style: theme.textTheme.bodySmall),
                for (final id in _subs)
                  _PlayerRow(
                    member: _member(id),
                    detail: _describe(_member(id)),
                    actions: [
                      TextButton(
                          onPressed: () => _toStarters(id),
                          child: const Text('Add to XI')),
                      IconButton(
                        tooltip: 'Remove',
                        onPressed: () => _toBench(id),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                Text('Other squad members', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (_bench.isEmpty)
                  Text('Everyone is in the XI or substitutes.',
                      style: theme.textTheme.bodySmall),
                for (final id in _bench)
                  _PlayerRow(
                    key: Key('bench-$id'),
                    member: _member(id),
                    detail: _describe(_member(id)),
                    actions: [
                      TextButton(
                          key: Key('bench-$id-add'),
                          onPressed: () => _toStarters(id),
                          child: const Text('Add to XI')),
                      TextButton(
                          onPressed: () => _toSubs(id),
                          child: const Text('Add as sub')),
                    ],
                  ),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              key: const Key('save-xi'),
              onPressed: errors.isEmpty && !_busy ? _save : null,
              child: const Text('Save playing XI'),
            ),
          ),
        ),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    super.key,
    required this.label,
    required this.on,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool on;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: on ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? color : Colors.black26),
        ),
        child: Text(label,
            style: TextStyle(
                color: on ? Colors.white : Colors.black54,
                fontWeight: FontWeight.w700,
                fontSize: 12)),
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    super.key,
    required this.member,
    required this.detail,
    required this.actions,
  });

  final TeamMember member;
  final String detail;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name, style: Theme.of(context).textTheme.titleSmall),
                  Text(detail, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (member.role != TeamRole.player)
              StatusChip(member.role.label, color: AppColors.red),
            ...actions,
          ],
        ),
      ),
    );
  }
}
