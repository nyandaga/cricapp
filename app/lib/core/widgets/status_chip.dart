import 'package:material_ui/material_ui.dart';

import '../../data/models/booking.dart';
import '../theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Color bookingStatusColor(BookingStatus s) => switch (s) {
      BookingStatus.confirmed => AppColors.green,
      BookingStatus.completed => AppColors.blue,
      BookingStatus.pendingPayment => AppColors.amber,
      BookingStatus.noShow => AppColors.red,
      BookingStatus.cancelled => AppColors.grey,
      BookingStatus.expired => AppColors.grey,
    };

class BookingStatusChip extends StatelessWidget {
  const BookingStatusChip(this.status, {super.key});
  final BookingStatus status;

  @override
  Widget build(BuildContext context) =>
      StatusChip(status.label, color: bookingStatusColor(status));
}
