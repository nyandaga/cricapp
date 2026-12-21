import 'pricing_rule.dart';
import '../../core/utils/dates.dart';

class SessionTemplate {
  const SessionTemplate({
    required this.id,
    required this.groundId,
    required this.name,
    required this.startMinutes,
    required this.endMinutes,
    required this.dayTypes,
  });

  final String id;
  final String groundId;

  /// "Morning", "Afternoon", "Full day" or "Evening".
  final String name;
  final int startMinutes;
  final int endMinutes;
  final Set<DayType> dayTypes;

  /// True when the two sessions share any time (Full day overlaps Morning and
  /// Afternoon). Back-to-back sessions (one ends when the next starts) do not
  /// overlap.
  bool overlaps(SessionTemplate other) =>
      startMinutes < other.endMinutes && other.startMinutes < endMinutes;

  DateTime startOn(DateTime date) =>
      DateTime(date.year, date.month, date.day).add(Duration(minutes: startMinutes));

  DateTime endOn(DateTime date) =>
      DateTime(date.year, date.month, date.day).add(Duration(minutes: endMinutes));

  String get timeLabel =>
      '${formatMinutes(startMinutes)} – ${formatMinutes(endMinutes)}';

  @override
  bool operator ==(Object other) => other is SessionTemplate && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
