import 'package:material_ui/material_ui.dart';

import '../../../data/models/match_scoring.dart';
import '../../../domain/scoring.dart';

Future<T?> _sheet<T>(
  BuildContext context,
  Widget Function(BuildContext) child,
) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (ctx) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
      ),
      child: child(ctx),
    ),
  ),
);

/// Pick one of [players]; returns the id.
Future<String?> pickPlayer(
  BuildContext context,
  String title,
  List<ScorePlayer> players,
) => _sheet<String>(
  context,
  (ctx) => ListView(
    shrinkWrap: true,
    children: [
      ListTile(title: Text(title, style: Theme.of(ctx).textTheme.titleMedium)),
      for (final p in players)
        ListTile(
          key: Key('pick-${p.id}'),
          title: Text(p.name),
          onTap: () => Navigator.of(ctx).pop(p.id),
        ),
    ],
  ),
);

/// Choose a number of runs.
Future<int?> pickRuns(
  BuildContext context,
  String title, {
  int from = 0,
  int to = 6,
}) => _sheet<int>(
  context,
  (ctx) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: Theme.of(ctx).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var r = from; r <= to; r++)
              OutlinedButton(
                key: Key('runs-$r'),
                onPressed: () => Navigator.of(ctx).pop(r),
                child: Text('$r'),
              ),
          ],
        ),
      ],
    ),
  ),
);

/// Runs off a no ball, and whether they came off the bat.
Future<Delivery?> pickNoBall(BuildContext context) =>
    _sheet<Delivery>(context, (ctx) {
      var runKind = RunKind.bat;
      return StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'No ball: runs besides the no ball',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final (kind, label) in const [
                    (RunKind.bat, 'Off the bat'),
                    (RunKind.bye, 'Byes'),
                    (RunKind.legBye, 'Leg byes'),
                  ])
                    ChoiceChip(
                      key: Key('nb-${kind.name}'),
                      label: Text(label),
                      selected: runKind == kind,
                      onSelected: (_) => setState(() => runKind = kind),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var r = 0; r <= 6; r++)
                    OutlinedButton(
                      key: Key('runs-$r'),
                      onPressed: () => Navigator.of(ctx).pop(
                        Delivery(
                          runs: r,
                          kind: BallKind.noBall,
                          runKind: runKind,
                        ),
                      ),
                      child: Text('$r'),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    });

/// How a batter got out, and on what sort of ball.
Future<Delivery?> pickWicket(
  BuildContext context, {
  required bool freeHit,
  required ScorePlayer striker,
  required ScorePlayer nonStriker,
  required ScorePlayer bowler,
  required List<ScorePlayer> fielders,
}) => _sheet<Delivery>(context, (ctx) {
  var kind = BallKind.fair;
  var type = wicketsAllowed(kind, freeHit: freeHit).first;
  var out = striker.id;
  String? fielder;
  var runs = 0;
  return StatefulBuilder(
    builder: (ctx, setState) {
      final types = wicketsAllowed(kind, freeHit: freeHit);
      if (!types.contains(type)) type = types.first;
      final eitherEnd =
          type == WicketType.runOut || type == WicketType.obstructing;
      final needsFielder =
          type == WicketType.caught ||
          type == WicketType.stumped ||
          type == WicketType.runOut;
      Widget chips<T>(
        String name,
        List<(T, String)> options,
        T selected,
        ValueChanged<T> onSelected,
      ) => Wrap(
        spacing: 8,
        children: [
          for (var i = 0; i < options.length; i++)
            ChoiceChip(
              key: Key('$name-$i'),
              label: Text(options[i].$2),
              selected: options[i].$1 == selected,
              onSelected: (_) => setState(() => onSelected(options[i].$1)),
            ),
        ],
      );
      return ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text('Wicket', style: Theme.of(ctx).textTheme.titleMedium),
          const Text('Ball'),
          chips(
            'kind',
            const [
              (BallKind.fair, 'Fair'),
              (BallKind.wide, 'Wide'),
              (BallKind.noBall, 'No ball'),
            ],
            kind,
            (v) => kind = v,
          ),
          const Text('How'),
          Wrap(
            spacing: 8,
            children: [
              for (final t in types)
                ChoiceChip(
                  key: Key('out-${t.name}'),
                  label: Text(t.label),
                  selected: t == type,
                  onSelected: (_) => setState(() => type = t),
                ),
            ],
          ),
          if (eitherEnd) ...[
            const Text('Who is out'),
            chips(
              'who',
              [(striker.id, striker.name), (nonStriker.id, nonStriker.name)],
              out,
              (v) => out = v,
            ),
            const Text('Runs completed'),
            chips(
              'done',
              const [(0, '0'), (1, '1'), (2, '2'), (3, '3')],
              runs,
              (v) => runs = v,
            ),
          ],
          if (needsFielder) ...[
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: const Key('out-fielder'),
              initialValue: fielder,
              decoration: const InputDecoration(labelText: 'Fielder'),
              items: [
                for (final p in fielders)
                  DropdownMenuItem(
                    value: p.id,
                    child: Text(
                      p.id == bowler.id ? '${p.name} (bowler)' : p.name,
                    ),
                  ),
              ],
              onChanged: (v) => fielder = v,
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('confirm-wicket'),
            onPressed: () => Navigator.of(ctx).pop(
              Delivery(
                kind: kind,
                runs: eitherEnd ? runs : 0,
                wicket: Wicket(
                  type,
                  eitherEnd ? out : striker.id,
                  fielderId: needsFielder ? fielder : null,
                ),
              ),
            ),
            child: const Text('Out'),
          ),
        ],
      );
    },
  );
});

enum Correction { runs, wide, noBall, bye, legBye, wicket, area, remove }

/// What to change about a ball already recorded.
Future<Correction?> pickCorrection(BuildContext context,
        {required String label, required Delivery old}) =>
    _sheet<Correction>(
      context,
      (ctx) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
              title: Text('Change this ball: $label',
                  style: Theme.of(ctx).textTheme.titleMedium)),
          for (final (c, text, icon) in [
            (Correction.runs, 'Runs off the bat', Icons.sports_cricket),
            (Correction.wide, 'Wide', Icons.swap_horiz),
            (Correction.noBall, 'No ball', Icons.block),
            (Correction.bye, 'Byes', Icons.directions_run),
            (Correction.legBye, 'Leg byes', Icons.airline_seat_legroom_extra),
            (Correction.wicket, 'Wicket', Icons.close),
            if (old.kind != BallKind.wide && old.runKind == RunKind.bat)
              (Correction.area, 'Where it went', Icons.radar),
            (Correction.remove, 'Remove this ball', Icons.delete_outline),
          ])
            ListTile(
              key: Key('fix-${c.name}'),
              leading: Icon(icon),
              title: Text(text),
              onTap: () => Navigator.of(ctx).pop(c),
            ),
        ],
      ),
    );
