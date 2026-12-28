import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_header.dart';
import '../../../domain/scoring.dart';

/// Every ball, newest first.
class CommentaryTab extends StatelessWidget {
  const CommentaryTab({super.key, required this.state});

  final MatchState state;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = state.innings.length - 1; i >= 0; i--) {
      items.add(SectionHeader(i == 0 ? '1st innings' : '2nd innings'));
      for (final line in state.innings[i].commentary.reversed) {
        items.add(_line(context, line));
      }
    }
    if (state.innings.every((s) => s.commentary.isEmpty)) {
      items.add(const Text('No balls bowled yet.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
      itemCount: items.length,
      itemBuilder: (_, i) => items[i],
    );
  }

  Widget _line(BuildContext context, CommentLine line) {
    final badge = line.badge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text(
              line.ball ?? '',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(
            child: Text(
              line.text,
              style: line.ball == null
                  ? Theme.of(context).textTheme.titleSmall
                  : null,
            ),
          ),
          if (badge != null)
            CircleAvatar(
              radius: 13,
              backgroundColor: badge == 'W' ? AppColors.red : AppColors.primary,
              child: Text(
                badge,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}
