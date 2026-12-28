import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/amenity_icon.dart';
import '../../../core/widgets/app_placeholder_image.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/rating_stars.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/ground.dart';
import '../../../data/models/ground_addon.dart';
import '../../../data/models/pricing_rule.dart';
import '../../../data/models/review.dart';
import '../../../data/models/session_template.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/booking_draft_provider.dart';

class GroundDetailScreen extends ConsumerWidget {
  const GroundDetailScreen({super.key, required this.groundId});

  final String groundId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ground = ref.watch(groundProvider(groundId));
    return Scaffold(
      body: AsyncValueView(
        value: ground,
        onRetry: () => ref.invalidate(groundProvider(groundId)),
        data: (g) => _Body(ground: g),
      ),
      bottomNavigationBar: ground.hasValue
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  key: const Key('book-a-session'),
                  onPressed: () {
                    ref.read(bookingDraftProvider.notifier).start(groundId);
                    context.push(AppRoutes.groundBook(groundId));
                  },
                  child: const Text('Book a session'),
                ),
              ),
            )
          : null,
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.ground});

  final Ground ground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final areas = ref.watch(areasProvider).asData?.value ?? const [];
    final areaName = areas
        .where((a) => a.id == ground.areaId)
        .map((a) => a.name)
        .firstOrNull ?? '';
    final templates = ref.watch(sessionTemplatesProvider(ground.id));
    final rules = ref.watch(pricingRulesProvider(ground.id));
    final addons = ref.watch(addonsProvider(ground.id));
    final reviews = ref.watch(reviewsProvider(ground.id));

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 200,
          flexibleSpace: FlexibleSpaceBar(
            background: AppPlaceholderImage(
                name: ground.name, height: 260, borderRadius: 0, iconSize: 56),
          ),
          title: Text(ground.name),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.list(
            children: [
              Text(ground.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 16),
                  const SizedBox(width: 4),
                  Expanded(child: Text('$areaName · ${ground.address}',
                      style: theme.textTheme.bodyMedium)),
                ],
              ),
              const SizedBox(height: 8),
              RatingStars(rating: ground.rating, count: ground.ratingCount, size: 20),
              const SizedBox(height: 16),
              Text(ground.description, style: theme.textTheme.bodyMedium),
              const SectionHeader('Ground details'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text('Pitch: ${ground.pitchType.label}')),
                  Chip(label: Text(ground.sizeCategory.label)),
                  for (final b in ground.ballTypesAllowed)
                    Chip(label: Text('${b.label} ball')),
                ],
              ),
              const SectionHeader('Amenities'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 4.5,
                children: [
                  for (final a in ground.amenities)
                    Row(children: [
                      Icon(amenityIcon(a), size: 20, color: AppColors.green),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(a.label, overflow: TextOverflow.ellipsis)),
                    ]),
                ],
              ),
              const SectionHeader('Sessions and prices'),
              AsyncValueView(
                value: templates,
                data: (t) => AsyncValueView(
                  value: rules,
                  data: (r) => _PriceTable(templates: t, rules: r),
                ),
              ),
              const SectionHeader('Add-ons'),
              AsyncValueView(
                value: addons,
                data: (a) => _AddonList(addons: a),
              ),
              const SectionHeader('Cancellation policy'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(ground.cancellationPolicy),
                ),
              ),
              SectionHeader('Reviews (${ground.ratingCount})'),
              AsyncValueView(
                value: reviews,
                data: (list) => list.isEmpty
                    ? const EmptyState(
                        icon: Icons.rate_review_outlined,
                        title: 'No reviews yet',
                        message: 'Be the first to review after your match.')
                    : Column(children: [
                        for (final r in list) _ReviewTile(review: r),
                      ]),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriceTable extends StatelessWidget {
  const _PriceTable({required this.templates, required this.rules});

  final List<SessionTemplate> templates;
  final List<PricingRule> rules;

  int? _price(String templateId, DayType type) {
    for (final r in rules) {
      if (r.sessionTemplateId == templateId && r.dayType == type) return r.pricePaise;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final head = theme.textTheme.labelMedium
        ?.copyWith(color: theme.colorScheme.outline);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [
              Expanded(flex: 4, child: Text('Session', style: head)),
              Expanded(flex: 2, child: Text('Weekday', style: head, textAlign: TextAlign.right)),
              Expanded(flex: 2, child: Text('Weekend', style: head, textAlign: TextAlign.right)),
            ]),
            const Divider(),
            for (final t in templates)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.name, style: theme.textTheme.titleSmall),
                        Text(t.timeLabel, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(formatPaise(_price(t.id, DayType.weekday) ?? 0),
                        textAlign: TextAlign.right),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(formatPaise(_price(t.id, DayType.weekend) ?? 0),
                        textAlign: TextAlign.right),
                  ),
                ]),
              ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Weekend = Sat, Sun and public holidays',
                  style: theme.textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddonList extends StatelessWidget {
  const _AddonList({required this.addons});
  final List<GroundAddon> addons;

  @override
  Widget build(BuildContext context) {
    if (addons.isEmpty) {
      return const Text('No add-ons offered at this ground.');
    }
    return Card(
      child: Column(
        children: [
          for (final a in addons)
            ListTile(
              dense: true,
              title: Text(a.name),
              subtitle: Text('Up to ${a.maxQty}'),
              trailing: Text(formatPaise(a.pricePaise),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(review.userName.characters.first,
                      style: const TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(review.userName, style: theme.textTheme.titleSmall)),
                Text(formatDate(review.createdAt), style: theme.textTheme.bodySmall),
              ]),
              const SizedBox(height: 6),
              RatingStars(rating: review.rating.toDouble(), showValue: false, size: 16),
              const SizedBox(height: 4),
              Text(review.comment),
            ],
          ),
        ),
      ),
    );
  }
}
