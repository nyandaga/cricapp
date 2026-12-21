import 'package:cricnation/data/models/blocked_session.dart';
import 'package:cricnation/data/models/booking.dart';
import 'package:cricnation/data/models/ground.dart';
import 'package:cricnation/data/models/pricing_rule.dart';
import 'package:cricnation/data/models/session_template.dart';

const both = {DayType.weekday, DayType.weekend};

SessionTemplate tmpl(String name, int start, int end, {Set<DayType> days = both}) =>
    SessionTemplate(
      id: 'g1-$name',
      groundId: 'g1',
      name: name,
      startMinutes: start,
      endMinutes: end,
      dayTypes: days,
    );

final morning = tmpl('Morning', 390, 750);
final afternoon = tmpl('Afternoon', 780, 1110);
final fullDay = tmpl('Full day', 390, 1110);
final evening = tmpl('Evening', 1110, 1350);
final allTemplates = [morning, afternoon, fullDay, evening];

Booking bookingFor(
  SessionTemplate t,
  DateTime date, {
  BookingStatus status = BookingStatus.confirmed,
  String id = 'b1',
}) =>
    Booking(
      id: id,
      groundId: t.groundId,
      groundName: 'Test Ground',
      teamId: 't1',
      teamName: 'Team',
      bookedByUserId: 'u1',
      contactPhone: '9000000000',
      sessionTemplateId: t.id,
      sessionName: t.name,
      date: date,
      startAt: t.startOn(date),
      endAt: t.endOn(date),
      status: status,
      source: BookingSource.app,
      ballType: BallType.leather,
      addons: const [],
      sessionPricePaise: 0,
      addonsPaise: 0,
      convenienceFeePaise: 0,
      totalPaise: 0,
      commissionPaise: 0,
      ownerAmountPaise: 0,
      createdAt: DateTime(2026, 1, 1),
    );

BlockedSession blockFor(DateTime date, {SessionTemplate? t}) => BlockedSession(
      id: 'bl1',
      groundId: 'g1',
      date: date,
      sessionTemplateId: t?.id,
      reason: 'Pitch maintenance',
    );
