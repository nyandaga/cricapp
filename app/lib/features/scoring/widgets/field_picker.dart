import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../data/models/match_scoring.dart';

/// The eight areas as drawn, clockwise from just right of straight.
List<FieldArea> areasFor({required bool leftHanded}) => leftHanded
    ? FieldArea.values.reversed.toList()
    : FieldArea.values;

/// Which of eight slices, clockwise from the top, [point] is in on a circle of
/// [size]; null outside the ground.
int? sliceAt(Offset point, double size) {
  final d = point - Offset(size / 2, size / 2);
  if (d.distance > size / 2) return null;
  final angle = (atan2(d.dx, -d.dy) + 2 * pi) % (2 * pi);
  return angle ~/ (pi / 4) % 8;
}

/// A ground to tap. Returns the chosen area, or null if skipped.
Future<FieldArea?> pickArea(BuildContext context,
        {required String batter, required bool leftHanded}) =>
    showModalBottomSheet<FieldArea>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) {
        final areas = areasFor(leftHanded: leftHanded);
        final size = min(MediaQuery.sizeOf(ctx).width - 32,
            MediaQuery.sizeOf(ctx).height * 0.55);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Where did $batter hit it?',
                    style: Theme.of(ctx).textTheme.titleMedium),
                Text(
                    '${leftHanded ? 'Left' : 'Right'}-hander, bowler at the top',
                    style: Theme.of(ctx).textTheme.bodySmall),
                const SizedBox(height: 8),
                GestureDetector(
                  key: const Key('ground'),
                  onTapUp: (t) {
                    final slice = sliceAt(t.localPosition, size);
                    if (slice != null) Navigator.of(ctx).pop(areas[slice]);
                  },
                  child: CustomPaint(
                      size: Size.square(size), painter: _Ground(areas)),
                ),
                TextButton(
                  key: const Key('skip-area'),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Skip'),
                ),
              ],
            ),
          ),
        );
      },
    );

class _Ground extends CustomPainter {
  _Ground(this.areas);

  final List<FieldArea> areas;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(centre, radius, Paint()..color = const Color(0xFF298646));
    final line = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1;
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      canvas.drawLine(
          centre, centre + Offset(sin(a), -cos(a)) * radius, line);
    }
    canvas.drawRect(
        Rect.fromCenter(
            center: centre - Offset(0, radius * 0.11),
            width: radius * 0.11,
            height: radius * 0.34),
        Paint()..color = const Color(0xFFF1E5CC));
    canvas.drawCircle(centre, 5, Paint()..color = const Color(0xFFC9302D));
    for (var i = 0; i < 8; i++) {
      final a = (i + 0.5) * pi / 4;
      final label = areas[i].label;
      final text = TextPainter(
        text: TextSpan(
          text: label[0].toUpperCase() + label.substring(1),
          style: const TextStyle(
              color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final at = centre + Offset(sin(a), -cos(a)) * radius * 0.68;
      text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_Ground old) => old.areas != areas;
}
