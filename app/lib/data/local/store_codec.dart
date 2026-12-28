import 'dart:convert';

import '../fake/fake_store.dart';
import '../models/blocked_session.dart';
import '../models/booking.dart';
import '../models/fee_due.dart';
import '../models/fixture.dart';
import '../models/ground.dart';
import '../models/ground_addon.dart';
import '../models/match_performance.dart';
import '../models/match_scoring.dart';
import '../models/payout.dart';
import '../models/player_profile.dart';
import '../models/playing_xi.dart';
import '../models/preference.dart';
import '../models/pricing_rule.dart';
import '../models/review.dart';
import '../models/team.dart';
import '../models/team_ground.dart';
import '../models/team_member.dart';

/// Bump when the saved shape changes in a way old data cannot be read.
const _version = 1;

typedef _Json = Map<String, dynamic>;

/// Everything the user can change, as JSON. Areas and session times are fixed
/// and come from the seed data.
String encodeStore(FakeStore s) => jsonEncode({
      'version': _version,
      'counters': [s.bookingSeq, s.idSeq],
      'grounds': [for (final g in s.grounds) _ground(g)],
      'pricing': [
        for (final r in s.pricingRules)
          [r.sessionTemplateId, r.dayType.name, r.pricePaise],
      ],
      'addons': [for (final a in s.addons) _addon(a)],
      'reviews': [for (final r in s.reviews) _review(r)],
      'bookings': [for (final b in s.bookings) _booking(b)],
      'blocks': [for (final b in s.blocks) _block(b)],
      'payouts': [for (final p in s.payouts) _payout(p)],
      'teams': [for (final t in s.teams) _team(t)],
      'xis': [for (final x in s.playingXis.values) _xi(x)],
      'matchXis': [for (final x in s.matchXis.values) _xi(x)],
      'fixtures': [for (final f in s.fixtures) _fixture(f)],
      'availability': {
        for (final e in s.availability.entries)
          e.key: {for (final a in e.value.entries) a.key: a.value.name},
      },
      'dues': [for (final d in s.dues) _due(d)],
      'teamGrounds': [for (final g in s.teamGrounds) _teamGround(g)],
      'preferences': {
        for (final e in s.preferences.entries) e.key: _preference(e.value),
      },
      'profiles': [for (final p in s.profiles.values) _profile(p)],
      'performances': [for (final p in s.performances) _performance(p)],
      'scorings': [for (final m in s.scorings.values) _scoring(m)],
    });

/// Replaces the contents of [s] with [data]. Throws if it cannot be read, and
/// [s] is then only partly filled, so discard it.
void restoreStore(FakeStore s, String data) {
  final j = jsonDecode(data) as _Json;
  if (j['version'] != _version) {
    throw const FormatException('Unknown data version');
  }
  List<T> list<T>(String key, T Function(_Json) read) =>
      [for (final e in j[key] as List) read(e as _Json)];
  void fill<T>(List<T> into, List<T> from) => into
    ..clear()
    ..addAll(from);

  final counters = j['counters'] as List;
  s.bookingSeq = counters[0] as int;
  s.idSeq = counters[1] as int;
  fill(s.grounds, list('grounds', _readGround));
  fill(s.pricingRules, [
    for (final r in j['pricing'] as List)
      PricingRule(
        sessionTemplateId: r[0] as String,
        dayType: DayType.values.byName(r[1] as String),
        pricePaise: r[2] as int,
      ),
  ]);
  fill(s.addons, list('addons', _readAddon));
  fill(s.reviews, list('reviews', _readReview));
  fill(s.bookings, list('bookings', _readBooking));
  fill(s.blocks, list('blocks', _readBlock));
  fill(s.payouts, list('payouts', _readPayout));
  fill(s.teams, list('teams', _readTeam));
  s.playingXis
    ..clear()
    ..addAll({for (final x in list('xis', _readXi)) x.teamId: x});
  s.matchXis
    ..clear()
    ..addAll({for (final x in list('matchXis', _readXi)) x.fixtureId!: x});
  fill(s.fixtures, list('fixtures', _readFixture));
  s.availability
    ..clear()
    ..addAll({
      for (final e in (j['availability'] as _Json).entries)
        e.key: {
          for (final a in (e.value as _Json).entries)
            a.key: Rsvp.values.byName(a.value as String),
        },
    });
  fill(s.dues, list('dues', _readDue));
  fill(s.teamGrounds, list('teamGrounds', _readTeamGround));
  s.preferences
    ..clear()
    ..addAll({
      for (final e in (j['preferences'] as _Json).entries)
        e.key: _readPreference(e.value as _Json),
    });
  s.profiles
    ..clear()
    ..addAll({for (final p in list('profiles', _readProfile)) p.userId: p});
  fill(s.performances, list('performances', _readPerformance));
  s.scorings
    ..clear()
    ..addAll({for (final m in list('scorings', _readScoring)) m.fixtureId: m});
}

String? _date(DateTime? d) => d?.toIso8601String();
DateTime _readDate(dynamic v) => DateTime.parse(v as String);
DateTime? _readMaybeDate(dynamic v) => v == null ? null : _readDate(v);

T? _maybe<T extends Enum>(List<T> values, dynamic name) =>
    name == null ? null : values.byName(name as String);

_Json _ground(Ground g) => {
      'id': g.id,
      'name': g.name,
      'areaId': g.areaId,
      'address': g.address,
      'description': g.description,
      'pitch': g.pitchType.name,
      'balls': [for (final b in g.ballTypesAllowed) b.name],
      'size': g.sizeCategory.name,
      'amenities': [for (final a in g.amenities) a.name],
      'rating': g.rating,
      'ratingCount': g.ratingCount,
      'lat': g.lat,
      'lng': g.lng,
      'ownerId': g.ownerId,
      'policy': g.cancellationPolicy,
    };

Ground _readGround(_Json j) => Ground(
      id: j['id'],
      name: j['name'],
      areaId: j['areaId'],
      address: j['address'],
      description: j['description'],
      pitchType: PitchType.values.byName(j['pitch']),
      ballTypesAllowed: {
        for (final b in j['balls'] as List) BallType.values.byName(b),
      },
      sizeCategory: GroundSize.values.byName(j['size']),
      amenities: {
        for (final a in j['amenities'] as List) Amenity.values.byName(a),
      },
      rating: (j['rating'] as num).toDouble(),
      ratingCount: j['ratingCount'],
      lat: (j['lat'] as num).toDouble(),
      lng: (j['lng'] as num).toDouble(),
      ownerId: j['ownerId'],
      cancellationPolicy: j['policy'],
    );

_Json _addon(GroundAddon a) => {
      'id': a.id,
      'groundId': a.groundId,
      'name': a.name,
      'kind': a.kind.name,
      'price': a.pricePaise,
      'max': a.maxQty,
    };

GroundAddon _readAddon(_Json j) => GroundAddon(
      id: j['id'],
      groundId: j['groundId'],
      name: j['name'],
      kind: AddonKind.values.byName(j['kind']),
      pricePaise: j['price'],
      maxQty: j['max'],
    );

_Json _review(Review r) => {
      'id': r.id,
      'groundId': r.groundId,
      'userId': r.userId,
      'userName': r.userName,
      'bookingId': r.bookingId,
      'rating': r.rating,
      'comment': r.comment,
      'createdAt': _date(r.createdAt),
    };

Review _readReview(_Json j) => Review(
      id: j['id'],
      groundId: j['groundId'],
      userId: j['userId'],
      userName: j['userName'],
      bookingId: j['bookingId'],
      rating: j['rating'],
      comment: j['comment'],
      createdAt: _readDate(j['createdAt']),
    );

_Json _booking(Booking b) => {
      'id': b.id,
      'groundId': b.groundId,
      'groundName': b.groundName,
      'teamId': b.teamId,
      'teamName': b.teamName,
      'userId': b.bookedByUserId,
      'phone': b.contactPhone,
      'templateId': b.sessionTemplateId,
      'sessionName': b.sessionName,
      'date': _date(b.date),
      'startAt': _date(b.startAt),
      'endAt': _date(b.endAt),
      'status': b.status.name,
      'source': b.source.name,
      'ball': b.ballType.name,
      'addons': [
        for (final a in b.addons) [a.addonId, a.name, a.qty, a.unitPricePaise],
      ],
      'session': b.sessionPricePaise,
      'addonsTotal': b.addonsPaise,
      'fee': b.convenienceFeePaise,
      'total': b.totalPaise,
      'commission': b.commissionPaise,
      'owner': b.ownerAmountPaise,
      'createdAt': _date(b.createdAt),
      'cancelledAt': _date(b.cancelledAt),
      'refund': b.refundPaise,
      'payment': b.paymentMode?.name,
      'collected': b.amountCollectedPaise,
    };

Booking _readBooking(_Json j) => Booking(
      id: j['id'],
      groundId: j['groundId'],
      groundName: j['groundName'],
      teamId: j['teamId'],
      teamName: j['teamName'],
      bookedByUserId: j['userId'],
      contactPhone: j['phone'],
      sessionTemplateId: j['templateId'],
      sessionName: j['sessionName'],
      date: _readDate(j['date']),
      startAt: _readDate(j['startAt']),
      endAt: _readDate(j['endAt']),
      status: BookingStatus.values.byName(j['status']),
      source: BookingSource.values.byName(j['source']),
      ballType: BallType.values.byName(j['ball']),
      addons: [
        for (final a in j['addons'] as List)
          BookingAddon(
              addonId: a[0], name: a[1], qty: a[2], unitPricePaise: a[3]),
      ],
      sessionPricePaise: j['session'],
      addonsPaise: j['addonsTotal'],
      convenienceFeePaise: j['fee'],
      totalPaise: j['total'],
      commissionPaise: j['commission'],
      ownerAmountPaise: j['owner'],
      createdAt: _readDate(j['createdAt']),
      cancelledAt: _readMaybeDate(j['cancelledAt']),
      refundPaise: j['refund'],
      paymentMode: _maybe(PaymentMode.values, j['payment']),
      amountCollectedPaise: j['collected'],
    );

_Json _block(BlockedSession b) => {
      'id': b.id,
      'groundId': b.groundId,
      'date': _date(b.date),
      'templateId': b.sessionTemplateId,
      'reason': b.reason,
    };

BlockedSession _readBlock(_Json j) => BlockedSession(
      id: j['id'],
      groundId: j['groundId'],
      date: _readDate(j['date']),
      sessionTemplateId: j['templateId'],
      reason: j['reason'],
    );

_Json _payout(Payout p) => {
      'id': p.id,
      'groundId': p.groundId,
      'from': _date(p.periodStart),
      'to': _date(p.periodEnd),
      'gross': p.grossPaise,
      'commission': p.commissionPaise,
      'net': p.netPaise,
      'status': p.status.name,
      'bookings': p.bookingIds,
      'paidOn': _date(p.paidOn),
    };

Payout _readPayout(_Json j) => Payout(
      id: j['id'],
      groundId: j['groundId'],
      periodStart: _readDate(j['from']),
      periodEnd: _readDate(j['to']),
      grossPaise: j['gross'],
      commissionPaise: j['commission'],
      netPaise: j['net'],
      status: PayoutStatus.values.byName(j['status']),
      bookingIds: List<String>.from(j['bookings']),
      paidOn: _readMaybeDate(j['paidOn']),
    );

_Json _team(Team t) => {
      'id': t.id,
      'name': t.name,
      'captainId': t.captainId,
      'area': t.homeArea,
      'code': t.joinCode,
      'short': t.shortName,
      'upi': t.upiId,
      'payee': t.upiPayeeName,
      'logo': t.logoPath,
      'colour': t.colour,
      'accent': t.accent,
      'members': [
        for (final m in t.members)
          {
            'userId': m.userId,
            'name': m.name,
            'role': m.role.name,
            'primary': m.primaryRole.name,
            'batting': m.battingStyle,
            'bowling': m.bowlingStyle,
            'phone': m.phone,
            'jersey': m.jersey,
          },
      ],
    };

Team _readTeam(_Json j) => Team(
      id: j['id'],
      name: j['name'],
      captainId: j['captainId'],
      homeArea: j['area'],
      joinCode: j['code'],
      shortName: j['short'],
      upiId: j['upi'],
      upiPayeeName: j['payee'],
      logoPath: j['logo'],
      colour: j['colour'],
      accent: j['accent'],
      members: [
        for (final m in j['members'] as List)
          TeamMember(
            userId: m['userId'],
            name: m['name'],
            role: TeamRole.values.byName(m['role']),
            primaryRole: PlayerRole.values.byName(m['primary']),
            battingStyle: m['batting'],
            bowlingStyle: m['bowling'],
            phone: m['phone'],
            jersey: m['jersey'],
          ),
      ],
    );

_Json _xi(PlayingXi x) => {
      'teamId': x.teamId,
      'fixtureId': x.fixtureId,
      'entries': [
        for (final e in x.entries)
          [e.userId, e.battingOrder, e.isCaptain, e.isKeeper, e.isSubstitute],
      ],
    };

PlayingXi _readXi(_Json j) => PlayingXi(
      teamId: j['teamId'],
      fixtureId: j['fixtureId'],
      entries: [
        for (final e in j['entries'] as List)
          PlayingXiEntry(
              userId: e[0],
              battingOrder: e[1],
              isCaptain: e[2],
              isKeeper: e[3],
              isSubstitute: e[4]),
      ],
    );

_Json _fixture(Fixture f) => {
      'id': f.id,
      'teamId': f.teamId,
      'opponent': f.opponent,
      'startAt': _date(f.startAt),
      'venue': f.venueName,
      'address': f.venueAddress,
      'map': f.mapLink,
      'format': f.format,
      'fee': f.feePaise,
      'home': f.isHome,
      'status': f.status.name,
      'venueId': f.venueId,
      'bookingId': f.bookingId,
      'result': f.result?.name,
    };

Fixture _readFixture(_Json j) => Fixture(
      id: j['id'],
      teamId: j['teamId'],
      opponent: j['opponent'],
      startAt: _readDate(j['startAt']),
      venueName: j['venue'],
      venueAddress: j['address'],
      mapLink: j['map'],
      format: j['format'],
      feePaise: j['fee'],
      isHome: j['home'],
      status: FixtureStatus.values.byName(j['status']),
      venueId: j['venueId'],
      bookingId: j['bookingId'],
      result: _maybe(MatchResult.values, j['result']),
    );

_Json _due(FeeDue d) => {
      'id': d.id,
      'teamId': d.teamId,
      'playerId': d.playerId,
      'name': d.playerName,
      'description': d.description,
      'amount': d.amountPaise,
      'fixtureId': d.fixtureId,
      'paidOn': _date(d.paidOn),
    };

FeeDue _readDue(_Json j) => FeeDue(
      id: j['id'],
      teamId: j['teamId'],
      playerId: j['playerId'],
      playerName: j['name'],
      description: j['description'],
      amountPaise: j['amount'],
      fixtureId: j['fixtureId'],
      paidOn: _readMaybeDate(j['paidOn']),
    );

_Json _teamGround(TeamGround g) => {
      'id': g.id,
      'teamId': g.teamId,
      'name': g.name,
      'address': g.address,
      'map': g.mapLink,
      'notes': g.notes,
    };

TeamGround _readTeamGround(_Json j) => TeamGround(
      id: j['id'],
      teamId: j['teamId'],
      name: j['name'],
      address: j['address'],
      mapLink: j['map'],
      notes: j['notes'],
    );

_Json _preference(Preference p) => {
      'ball': p.ballType?.name,
      'session': p.session.name,
      'day': p.day.name,
      'budget': p.maxBudgetPaise,
      'areas': p.areaIds.toList(),
    };

Preference _readPreference(_Json j) => Preference(
      ballType: _maybe(BallType.values, j['ball']),
      session: SessionPreference.values.byName(j['session']),
      day: DayPreference.values.byName(j['day']),
      maxBudgetPaise: j['budget'],
      areaIds: Set<String>.from(j['areas']),
    );

_Json _profile(PlayerProfile p) => {
      'userId': p.userId,
      'name': p.name,
      'age': p.age,
      'role': p.role.name,
      'batting': p.battingStyle,
      'bowling': p.bowlingStyle,
      'photo': p.photoPath,
      'teamId': p.primaryTeamId,
    };

PlayerProfile _readProfile(_Json j) => PlayerProfile(
      userId: j['userId'],
      name: j['name'],
      age: j['age'],
      role: PlayerRole.values.byName(j['role']),
      battingStyle: j['batting'],
      bowlingStyle: j['bowling'],
      photoPath: j['photo'],
      primaryTeamId: j['teamId'],
    );

_Json _performance(MatchPerformance p) => {
      'fixtureId': p.fixtureId,
      'userId': p.userId,
      'batted': p.batted,
      'notOut': p.notOut,
      'n': [
        p.runs, p.ballsFaced, p.fours, p.sixes, p.ballsBowled, p.maidens, //
        p.runsConceded, p.wickets, p.catches, p.stumpings, p.runOuts,
      ],
    };

MatchPerformance _readPerformance(_Json j) {
  final n = List<int>.from(j['n']);
  return MatchPerformance(
    fixtureId: j['fixtureId'],
    userId: j['userId'],
    batted: j['batted'],
    notOut: j['notOut'],
    runs: n[0],
    ballsFaced: n[1],
    fours: n[2],
    sixes: n[3],
    ballsBowled: n[4],
    maidens: n[5],
    runsConceded: n[6],
    wickets: n[7],
    catches: n[8],
    stumpings: n[9],
    runOuts: n[10],
  );
}

_Json _scoring(MatchScoring m) => {
      'fixtureId': m.fixtureId,
      'overs': m.overs,
      'home': [for (final p in m.home) _player(p)],
      'away': [for (final p in m.away) _player(p)],
      'wonToss': m.homeWonToss,
      'bats': m.tossWinnerBats,
      'innings': [
        for (final i in m.innings) [for (final e in i) _event(e)],
      ],
    };

MatchScoring _readScoring(_Json j) => MatchScoring(
      fixtureId: j['fixtureId'],
      overs: j['overs'],
      home: [for (final p in j['home'] as List) _readPlayer(p)],
      away: [for (final p in j['away'] as List) _readPlayer(p)],
      homeWonToss: j['wonToss'],
      tossWinnerBats: j['bats'],
      innings: [
        for (final i in j['innings'] as List)
          [for (final e in i as List) _readEvent(e)],
      ],
    );

List<Object> _player(ScorePlayer p) => [p.id, p.name, p.leftHanded];

ScorePlayer _readPlayer(dynamic p) =>
    ScorePlayer(p[0], p[1], leftHanded: p[2]);

_Json _event(ScoreEvent e) => switch (e) {
      SetStriker(:final playerId) => {'t': 'striker', 'id': playerId},
      SetNonStriker(:final playerId) => {'t': 'nonStriker', 'id': playerId},
      SetBowler(:final playerId) => {'t': 'bowler', 'id': playerId},
      SwapStrike() => {'t': 'swap'},
      Retire(:final playerId, :final out) => {
          't': 'retire',
          'id': playerId,
          'out': out,
        },
      Penalty(:final runs) => {'t': 'penalty', 'runs': runs},
      EndInnings() => {'t': 'end'},
      Delivery d => {
          't': 'ball',
          'runs': d.runs,
          'kind': d.kind.name,
          'from': d.runKind.name,
          'area': d.area?.name,
          if (d.wicket case final w?)
            'wicket': [w.type.name, w.outId, w.fielderId],
        },
    };

ScoreEvent _readEvent(dynamic j) => switch (j['t'] as String) {
      'striker' => SetStriker(j['id']),
      'nonStriker' => SetNonStriker(j['id']),
      'bowler' => SetBowler(j['id']),
      'swap' => const SwapStrike(),
      'retire' => Retire(j['id'], out: j['out']),
      'penalty' => Penalty(j['runs']),
      'end' => const EndInnings(),
      'ball' => Delivery(
          runs: j['runs'],
          kind: BallKind.values.byName(j['kind']),
          runKind: RunKind.values.byName(j['from']),
          area: _maybe(FieldArea.values, j['area']),
          wicket: j['wicket'] == null
              ? null
              : Wicket(
                  WicketType.values.byName(j['wicket'][0]), j['wicket'][1],
                  fielderId: j['wicket'][2]),
        ),
      final other => throw FormatException('Unknown event $other'),
    };
