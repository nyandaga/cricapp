import 'ground.dart';

enum SessionPreference {
  any('Any time'),
  morning('Morning'),
  afternoon('Afternoon'),
  evening('Evening'),
  fullDay('Full day');

  const SessionPreference(this.label);
  final String label;
}

enum DayPreference {
  any('Any day'),
  weekday('Weekday'),
  weekend('Weekend');

  const DayPreference(this.label);
  final String label;
}

class Preference {
  const Preference({
    this.ballType,
    this.session = SessionPreference.any,
    this.day = DayPreference.any,
    this.maxBudgetPaise,
    this.areaIds = const {},
  });

  /// null = no preference.
  final BallType? ballType;
  final SessionPreference session;
  final DayPreference day;
  final int? maxBudgetPaise;
  final Set<String> areaIds;

  bool get isEmpty =>
      ballType == null &&
      session == SessionPreference.any &&
      day == DayPreference.any &&
      maxBudgetPaise == null &&
      areaIds.isEmpty;

  Preference copyWith({
    BallType? ballType,
    bool clearBallType = false,
    SessionPreference? session,
    DayPreference? day,
    int? maxBudgetPaise,
    bool clearBudget = false,
    Set<String>? areaIds,
  }) =>
      Preference(
        ballType: clearBallType ? null : (ballType ?? this.ballType),
        session: session ?? this.session,
        day: day ?? this.day,
        maxBudgetPaise:
            clearBudget ? null : (maxBudgetPaise ?? this.maxBudgetPaise),
        areaIds: areaIds ?? this.areaIds,
      );
}
