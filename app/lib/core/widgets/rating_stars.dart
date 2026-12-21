import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Read-only star rating with an optional numeric label.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.count,
    this.showValue = true,
  });

  final double rating;
  final double size;
  final int? count;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    final stars = <Widget>[];
    for (var i = 1; i <= 5; i++) {
      final IconData icon;
      if (rating >= i - 0.25) {
        icon = Icons.star_rounded;
      } else if (rating >= i - 0.75) {
        icon = Icons.star_half_rounded;
      } else {
        icon = Icons.star_outline_rounded;
      }
      stars.add(Icon(icon, size: size, color: AppColors.amber));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...stars,
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            count == null
                ? rating.toStringAsFixed(1)
                : '${rating.toStringAsFixed(1)} ($count)',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// Tappable 1–5 star input.
class RatingInput extends StatelessWidget {
  const RatingInput({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            key: Key('rating-star-$i'),
            iconSize: 40,
            padding: EdgeInsets.zero,
            onPressed: () => onChanged(i),
            icon: Icon(
              i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
              color: AppColors.amber,
            ),
          ),
      ],
    );
  }
}
