import 'package:material_ui/material_ui.dart';

/// A scorecard table: a wide name column, then narrow number columns.
class ScoreTable extends StatelessWidget {
  const ScoreTable({
    super.key,
    required this.columns,
    required this.rows,
    this.notes,
  });

  final List<String> columns;
  final List<List<String>> rows;

  /// Small text under a row's name (how the batter got out).
  final List<String>? notes;

  Widget _row(
    BuildContext context,
    List<String> cells, {
    String? note,
    bool header = false,
  }) {
    final theme = Theme.of(context);
    final style = header ? theme.textTheme.labelMedium : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cells.first, style: style),
                if (note != null) Text(note, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          for (var i = 1; i < cells.length; i++)
            SizedBox(
              width: i == cells.length - 1 ? 52 : 30,
              child: Text(cells[i], textAlign: TextAlign.end, style: style),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          children: [
            _row(context, columns, header: true),
            const Divider(height: 1),
            for (var i = 0; i < rows.length; i++)
              _row(context, rows[i], note: notes?[i]),
          ],
        ),
      ),
    );
  }
}
