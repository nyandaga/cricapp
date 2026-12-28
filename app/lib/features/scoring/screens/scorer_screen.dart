import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/fixture.dart';
import '../../../data/models/match_scoring.dart';
import '../../../data/models/team.dart';
import '../../../domain/scoring.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/session_provider.dart';
import '../widgets/field_picker.dart';
import '../widgets/match_data.dart';
import '../widgets/scoring_dialogs.dart';
import '../widgets/summary_tab.dart';

/// Where the captain or vice-captain records each ball.
class ScorerScreen extends ConsumerWidget {
  const ScorerScreen({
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
      appBar: AppBar(title: const Text('Scoring')),
      body: MatchData(
        teamId: teamId,
        fixtureId: fixtureId,
        builder: (team, fixture, scoring) {
          if (scoring == null || !team.canManage(userId)) {
            return const EmptyState(
              icon: Icons.lock_outline,
              title: 'Not available',
              message: 'Only the captain or vice-captain can score.',
            );
          }
          return _Pad(team: team, fixture: fixture, scoring: scoring);
        },
      ),
    );
  }
}

class _Pad extends ConsumerStatefulWidget {
  const _Pad({
    required this.team,
    required this.fixture,
    required this.scoring,
  });

  final Team team;
  final Fixture fixture;
  final MatchScoring scoring;

  @override
  ConsumerState<_Pad> createState() => _PadState();
}

class _PadState extends ConsumerState<_Pad> {
  /// The newest record, ahead of the provider while it reloads.
  late MatchScoring _scoring = widget.scoring;

  Future<void> _save(MatchScoring next) {
    setState(() => _scoring = next);
    return ref
        .read(appActionsProvider)
        .saveScoring(
          next,
          homeName: widget.team.name,
          awayName: widget.fixture.opponent,
        );
  }

  Future<void> _add(ScoreEvent event) => _save(addEvents(_scoring, [event]));

  bool _askArea = true;

  /// Whether the bat met the ball in a way worth placing.
  bool _wasHit(Delivery d) =>
      d.kind != BallKind.wide &&
      d.runKind == RunKind.bat &&
      (d.runs > 0 || d.wicket?.type == WicketType.caught);

  Future<Delivery> _placed(Delivery d, ScorePlayer striker) async {
    if (!_askArea || !_wasHit(d) || !mounted) return d;
    return d.withArea(await pickArea(context,
        batter: striker.name, leftHanded: striker.leftHanded));
  }

  /// Change or remove one ball of the current over.
  Future<void> _editBall(int at, String label) async {
    final m = _scoring;
    final before = stateBefore(m, at);
    final homeBats = m.homeBats(m.innings.length - 1);
    final batting = homeBats ? m.home : m.away;
    final bowling = homeBats ? m.away : m.home;
    final old = m.innings.last[at] as Delivery;
    ScorePlayer player(String id) =>
        [...m.home, ...m.away].firstWhere((p) => p.id == id);
    final striker = player(before.strikerId!);

    final choice = await pickCorrection(context, label: label, old: old);
    if (choice == null || !mounted) return;
    Delivery? ball;
    String? newBatter;
    switch (choice) {
      case Correction.remove:
        break;
      case Correction.area:
        final area = await pickArea(context,
            batter: striker.name, leftHanded: striker.leftHanded);
        if (area == null) return;
        ball = old.withArea(area);
      case Correction.wide:
        final r = await pickRuns(context, 'Wide: extra runs taken', to: 4);
        if (r == null) return;
        ball = Delivery(runs: r, kind: BallKind.wide);
      case Correction.noBall:
        ball = await pickNoBall(context);
        if (ball == null) return;
      case Correction.bye || Correction.legBye:
        final r = await pickRuns(context, 'Runs', from: 1);
        if (r == null) return;
        ball = Delivery(
            runs: r,
            runKind: choice == Correction.bye ? RunKind.bye : RunKind.legBye);
      case Correction.runs:
        final r = await pickRuns(context, 'Runs off the bat');
        if (r == null) return;
        ball = Delivery(runs: r);
      case Correction.wicket:
        ball = await pickWicket(
          context,
          freeHit: before.freeHit,
          striker: striker,
          nonStriker: player(before.nonStrikerId!),
          bowler: player(before.bowlerId!),
          fielders: bowling,
        );
        if (ball == null || !mounted) return;
        if (old.wicket == null) {
          final waiting = [
            for (final p in batting)
              if (p.id != before.strikerId &&
                  p.id != before.nonStrikerId &&
                  !(before.batters[p.id]?.isOut ?? false))
                p
          ];
          if (waiting.isNotEmpty) {
            newBatter = await pickPlayer(context, 'Who came in?', waiting);
            if (newBatter == null) return;
          }
        }
    }
    if (ball != null && choice != Correction.area) {
      ball = await _placed(ball, striker);
    }
    if (!mounted) return;
    final next = editBall(m, at, ball, newBatter: newBatter);
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Later balls would not make sense after that change. '
              'Use Undo to go back to it.')));
      return;
    }
    await _save(next);
  }

  @override
  Widget build(BuildContext context) {
    final m = _scoring;
    final state = MatchState(m);
    final s = state.current;
    final index = state.innings.length - 1;
    final batting = m.homeBats(index) ? m.home : m.away;
    final bowling = m.homeBats(index) ? m.away : m.home;
    final names = playerNames(m);
    final result = matchResult(
      m,
      state,
      homeName: widget.team.name,
      awayName: widget.fixture.opponent,
    );

    final waiting = batting
        .where(
          (p) =>
              p.id != s.strikerId &&
              p.id != s.nonStrikerId &&
              !(s.batters[p.id]?.isOut ?? false),
        )
        .toList();
    final needStriker = s.strikerId == null && waiting.isNotEmpty;
    final needNonStriker =
        s.nonStrikerId == null &&
        waiting.length > (s.strikerId == null ? 1 : 0);
    final needBowler = s.bowlerId == null;
    final ready =
        !s.complete &&
        s.strikerId != null &&
        s.bowlerId != null &&
        s.nonStrikerId != null;

    Future<void> choose(
      String title,
      List<ScorePlayer> from,
      ScoreEvent Function(String) event,
    ) async {
      final id = await pickPlayer(context, title, from);
      if (id != null) await _add(event(id));
    }

    Widget key(
      String id,
      String label,
      Future<void> Function() onTap, {
      Color? colour,
    }) => FractionallySizedBox(
      widthFactor: 0.235,
      child: FilledButton(
        key: Key('ball-$id'),
        style: FilledButton.styleFrom(
          backgroundColor: colour,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: ready ? onTap : null,
        child: Text(label),
      ),
    );

    ScorePlayer player(String id) =>
        [...m.home, ...m.away].firstWhere((p) => p.id == id);

    Future<void> bowled(Delivery d) async =>
        _add(await _placed(d, player(s.strikerId!)));
    Future<void> runs(int r) => bowled(Delivery(runs: r));
    Future<void> extra(RunKind kind, String title) async {
      final r = await pickRuns(context, title, from: 1);
      if (r != null) await _add(Delivery(runs: r, runKind: kind));
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        ScoreSummary(
          scoring: m,
          state: state,
          homeName: widget.team.name,
          awayName: widget.fixture.opponent,
          onBallTap: (i) => _editBall(s.thisOverEvents[i], s.thisOver[i]),
        ),
        if (result != null) ...[
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('scoring-done'),
            // To the result, wherever scoring was opened from.
            onPressed: () => context.go(
              AppRoutes.matchScore(widget.team.id, widget.fixture.id),
            ),
            child: const Text('Done'),
          ),
        ] else if (state.atBreak) ...[
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('second-innings'),
            onPressed: () => _save(
              m.copyWith(innings: [...m.innings, const <ScoreEvent>[]]),
            ),
            child: Text('Start second innings (target ${state.target})'),
          ),
        ] else ...[
          if (needStriker)
            OutlinedButton(
              key: const Key('choose-striker'),
              onPressed: () =>
                  choose('Batter on strike', waiting, (id) => SetStriker(id)),
              child: const Text('Choose striker'),
            ),
          if (needNonStriker)
            OutlinedButton(
              key: const Key('choose-non-striker'),
              onPressed: () => choose(
                'Batter at the other end',
                waiting,
                (id) => SetNonStriker(id),
              ),
              child: const Text('Choose non-striker'),
            ),
          if (needBowler)
            OutlinedButton(
              key: const Key('choose-bowler'),
              onPressed: () => choose('Bowler', [
                for (final p in bowling)
                  if (p.id != s.previousBowlerId) p,
              ], (id) => SetBowler(id)),
              child: const Text('Choose bowler'),
            ),
          if (s.freeHit)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'FREE HIT',
                key: Key('free-hit'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          SwitchListTile(
            key: const Key('ask-area'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text('Ask where the ball went'),
            value: _askArea,
            onChanged: (v) => setState(() => _askArea = v),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final r in const [0, 1, 2, 3, 4, 6])
                key('$r', '$r', () => runs(r)),
              key('more', '5+', () async {
                final r = await pickRuns(context, 'Runs', from: 5, to: 10);
                if (r != null) await runs(r);
              }),
              key('wicket', 'OUT', () async {
                final d = await pickWicket(
                  context,
                  freeHit: s.freeHit,
                  striker: player(s.strikerId!),
                  nonStriker: player(s.nonStrikerId!),
                  bowler: player(s.bowlerId!),
                  fielders: bowling,
                );
                if (d != null) await bowled(d);
              }, colour: AppColors.red),
              key('wide', 'WD', () async {
                final r = await pickRuns(
                  context,
                  'Wide: extra runs taken',
                  to: 4,
                );
                if (r != null) {
                  await _add(Delivery(runs: r, kind: BallKind.wide));
                }
              }, colour: AppColors.amber),
              key('noball', 'NB', () async {
                final d = await pickNoBall(context);
                if (d != null) await bowled(d);
              }, colour: AppColors.amber),
              key(
                'bye',
                'BYE',
                () => extra(RunKind.bye, 'Byes'),
                colour: AppColors.blue,
              ),
              key(
                'legbye',
                'LB',
                () => extra(RunKind.legBye, 'Leg byes'),
                colour: AppColors.blue,
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            TextButton.icon(
              key: const Key('undo'),
              onPressed: m.innings.length == 1 && m.innings.first.isEmpty
                  ? null
                  : () => _save(undoLast(m)),
              icon: const Icon(Icons.undo),
              label: const Text('Undo'),
            ),
            if (!s.complete) ...[
              TextButton(
                key: const Key('swap-strike'),
                onPressed: () => _add(const SwapStrike()),
                child: const Text('Swap strike'),
              ),
              TextButton(
                key: const Key('change-bowler'),
                onPressed: needBowler
                    ? null
                    : () => choose('New bowler', [
                        for (final p in bowling)
                          if (p.id != s.bowlerId && p.id != s.previousBowlerId)
                            p,
                      ], (id) => SetBowler(id)),
                child: const Text('Change bowler'),
              ),
              TextButton(
                key: const Key('retire'),
                onPressed: s.strikerId == null && s.nonStrikerId == null
                    ? null
                    : () => _retire(s, names),
                child: const Text('Retire'),
              ),
              TextButton(
                key: const Key('penalty'),
                onPressed: () async {
                  final r = await pickRuns(
                    context,
                    'Penalty runs to the batting side',
                    from: 1,
                    to: 10,
                  );
                  if (r != null) await _add(Penalty(r));
                },
                child: const Text('Penalty'),
              ),
              TextButton(
                key: const Key('change-overs'),
                onPressed: () async {
                  final o = await pickRuns(
                    context,
                    'Overs per side',
                    from: s.legalBalls ~/ 6 + 1,
                    to: 50,
                  );
                  if (o != null) await _save(m.copyWith(overs: o));
                },
                child: Text('Overs: ${m.overs}'),
              ),
              TextButton(
                key: const Key('end-innings'),
                onPressed: _endInnings,
                child: const Text('End innings'),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _retire(InningsState s, Map<String, String> names) async {
    final id = await pickPlayer(context, 'Who is retiring?', [
      for (final id in [s.strikerId, s.nonStrikerId].nonNulls)
        ScorePlayer(id, names[id]!),
    ]);
    if (id == null || !mounted) return;
    final out = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${names[id]} retires'),
        content: const Text('Retired hurt can bat again. Retired out cannot.'),
        actions: [
          TextButton(
            key: const Key('retired-out'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Retired out'),
          ),
          TextButton(
            key: const Key('retired-hurt'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Retired hurt'),
          ),
        ],
      ),
    );
    if (out != null) await _add(Retire(id, out: out));
  }

  Future<void> _endInnings() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End this innings?'),
        content: const Text('Use this if no more balls will be bowled.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep scoring'),
          ),
          TextButton(
            key: const Key('confirm-end-innings'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('End innings'),
          ),
        ],
      ),
    );
    if (yes == true) await _add(const EndInnings());
  }
}
