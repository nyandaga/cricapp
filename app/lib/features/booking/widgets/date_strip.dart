import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';

/// Horizontal strip of dates (14-day booking window or an owner week).
class DateStrip extends StatelessWidget {
  const DateStrip({
    super.key,
    required this.dates,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> dates;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: dates.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final d = dates[i];
          final isSel = isSameDay(d, selected);
          return InkWell(
            key: Key('date-${d.year}-${d.month}-${d.day}'),
            borderRadius: BorderRadius.circular(14),
            onTap: () => onSelected(d),
            child: Container(
              width: 56,
              decoration: BoxDecoration(
                color: isSel ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: isSel ? AppColors.primary : AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(weekdayShort(d),
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: isSel ? Colors.white70 : theme.colorScheme.outline)),
                  Text(dayNumber(d),
                      style: theme.textTheme.titleLarge?.copyWith(
                          color: isSel ? Colors.white : AppColors.primary)),
                  Text(monthShort(d),
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: isSel ? Colors.white70 : theme.colorScheme.outline)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
