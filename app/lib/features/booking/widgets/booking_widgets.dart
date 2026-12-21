import 'package:material_ui/material_ui.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/booking.dart';

/// One row of a price breakdown.
class PriceRow extends StatelessWidget {
  const PriceRow(this.label, this.paise,
      {super.key, this.bold = false, this.negative = false, this.note});

  final String label;
  final int paise;
  final bool bold;
  final bool negative;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: style),
                if (note != null)
                  Text(note!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Text('${negative ? '− ' : ''}${formatPaise(paise)}', style: style),
        ],
      ),
    );
  }
}

/// Label/value line used on detail screens.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.outline)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

/// List tile for a booking (player My bookings and owner list).
class BookingTile extends StatelessWidget {
  const BookingTile({
    super.key,
    required this.booking,
    required this.onTap,
    this.title,
    this.showSource = false,
  });

  final Booking booking;
  final VoidCallback onTap;

  /// Defaults to the ground name (the owner list passes the team name).
  final String? title;
  final bool showSource;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(monthShort(booking.date).toUpperCase(),
                        style: theme.textTheme.labelSmall),
                    Text(dayNumber(booking.date),
                        style: theme.textTheme.titleLarge),
                    Text(weekdayShort(booking.date),
                        style: theme.textTheme.labelSmall),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title ?? booking.groundName,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                        '${booking.sessionName} · '
                        '${formatMinutes(booking.startAt.hour * 60 + booking.startAt.minute)}',
                        style: theme.textTheme.bodySmall),
                    if (title == null)
                      Text(booking.teamName, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        BookingStatusChip(booking.status),
                        if (showSource)
                          StatusChip(booking.source.label,
                              color: booking.source == BookingSource.app
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatPaise(booking.totalPaise),
                      style: theme.textTheme.titleSmall),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
