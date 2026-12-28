import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/amenity_icon.dart';
import '../../../core/widgets/app_placeholder_image.dart';
import '../../../core/widgets/rating_stars.dart';
import '../../../providers/ground_providers.dart';

/// Full-width card used in the Grounds list.
class GroundCard extends StatelessWidget {
  const GroundCard({super.key, required this.data, required this.onTap});

  final GroundCardData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = data.ground;
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPlaceholderImage(name: g.name, height: 130),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(g.name, style: theme.textTheme.titleMedium),
                  ),
                  RatingStars(rating: g.rating, count: g.ratingCount, size: 15),
                ],
              ),
              const SizedBox(height: 4),
              Text('${data.areaName} · ${g.pitchType.label} · ${g.sizeCategory.label}',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final a in g.amenities.take(5))
                          Tooltip(
                            message: a.label,
                            child: Icon(amenityIcon(a),
                                size: 18, color: theme.colorScheme.outline),
                          ),
                      ],
                    ),
                  ),
                  Text('from ', style: theme.textTheme.bodySmall),
                  Text(formatPaise(data.fromPricePaise),
                      style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.primary, fontWeight: FontWeight.w700)),
                  Text(' / session', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact card for horizontal lists (Home recommendations).
class GroundMiniCard extends StatelessWidget {
  const GroundMiniCard({super.key, required this.data, required this.onTap});

  final GroundCardData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = data.ground;
    final theme = Theme.of(context);
    return SizedBox(
      width: 220,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppPlaceholderImage(name: g.name, height: 90, showName: false),
                const SizedBox(height: 8),
                Text(g.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall),
                Text(data.areaName, style: theme.textTheme.bodySmall),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.amber),
                    Text(' ${g.rating.toStringAsFixed(1)}',
                        style: theme.textTheme.bodySmall),
                    const Spacer(),
                    Text(formatPaise(data.fromPricePaise),
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
