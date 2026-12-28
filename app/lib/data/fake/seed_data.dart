import '../../core/config/business_config.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/money.dart';
import '../../domain/refund.dart';
import '../models/area.dart';
import '../models/blocked_session.dart';
import '../models/booking.dart';
import '../models/fee_due.dart';
import '../models/fixture.dart';
import '../models/city.dart';
import '../models/ground.dart';
import '../models/ground_addon.dart';
import '../models/payout.dart';
import '../models/playing_xi.dart';
import '../models/preference.dart';
import '../models/pricing_rule.dart';
import '../models/review.dart';
import '../models/session_template.dart';
import '../models/team.dart';
import '../models/team_ground.dart';
import '../models/team_member.dart';
import 'fake_store.dart';

const hyderabad = City(id: 'city-hyd', name: 'Hyderabad');

const ravisId = 'user-ravi';
const ravisName = 'Ravi Kumar';
const ownerId = 'user-srinivas';
const greenfieldId = 'g-greenfield';

const gladiatorsId = 'team-gladiators';
const strikersId = 'team-strikers';

/// Fills a [FakeStore] with fictional Hyderabad data. All dates are relative to
/// `store.now`, so the prototype always looks current.
class SeedData {
  const SeedData._();

  static FakeStore create({
    DateTime Function()? clock,
    Duration latency = const Duration(milliseconds: 300),
  }) {
    final store = FakeStore(clock: clock, latency: latency);
    _areas(store);
    _grounds(store);
    _reviews(store);
    _teams(store);
    _fixtures(store);
    _dues(store);
    store.teamGrounds.add(const TeamGround(
      id: 'tg-practice',
      teamId: gladiatorsId,
      name: 'ORR Practice Nets',
      address: 'Near Gachibowli ORR exit 1, Hyderabad',
      notes: 'Enter from the service road; park inside the gate.',
    ));
    store.preferences[ravisId] = const Preference(
      ballType: BallType.leather,
      session: SessionPreference.morning,
      day: DayPreference.weekend,
      maxBudgetPaise: 1000000,
      areaIds: {'a-gachibowli', 'a-kondapur'},
    );
    _blocks(store);
    _ravisBookings(store);
    _greenfieldBookings(store);
    _payouts(store);
    return store;
  }

  // ---------------------------------------------------------------- areas

  static void _areas(FakeStore s) {
    const names = {
      'a-gachibowli': 'Gachibowli',
      'a-kondapur': 'Kondapur',
      'a-kukatpally': 'Kukatpally',
      'a-miyapur': 'Miyapur',
      'a-uppal': 'Uppal',
      'a-lbnagar': 'LB Nagar',
      'a-secunderabad': 'Secunderabad',
      'a-shamshabad': 'Shamshabad',
    };
    names.forEach((id, name) =>
        s.areas.add(Area(id: id, cityId: hyderabad.id, name: name)));
  }

  // --------------------------------------------------------------- grounds

  static int _round50(double paise) => (paise / 5000).round() * 5000;

  static void _grounds(FakeStore s) {
    // id, name, area, pitch, size, balls, amenities, rating, count, morning
    // price (₹), weekend uplift %, has afternoon, lat, lng, address, text
    void add({
      required String id,
      required String name,
      required String areaId,
      required PitchType pitch,
      required GroundSize size,
      required Set<BallType> balls,
      required Set<Amenity> amenities,
      required double rating,
      required int ratings,
      required int morningRupees,
      required int weekendPct,
      required bool afternoon,
      required double lat,
      required double lng,
      required String address,
      required String description,
      required Set<String> addonIds,
    }) {
      s.grounds.add(Ground(
        id: id,
        name: name,
        areaId: areaId,
        address: address,
        description: description,
        pitchType: pitch,
        ballTypesAllowed: balls,
        sizeCategory: size,
        amenities: amenities,
        rating: rating,
        ratingCount: ratings,
        lat: lat,
        lng: lng,
        ownerId: id == greenfieldId ? ownerId : 'owner-$id',
        cancellationPolicy: BusinessConfig.defaultCancellationPolicy,
      ));

      const both = {DayType.weekday, DayType.weekend};
      void session(String key, String name, int start, int end, double factor) {
        final tid = '$id-$key';
        s.templates.add(SessionTemplate(
          id: tid,
          groundId: id,
          name: name,
          startMinutes: start,
          endMinutes: end,
          dayTypes: both,
        ));
        final weekday = _round50(morningRupees * 100 * factor);
        s.pricingRules.add(PricingRule(
            sessionTemplateId: tid, dayType: DayType.weekday, pricePaise: weekday));
        s.pricingRules.add(PricingRule(
            sessionTemplateId: tid,
            dayType: DayType.weekend,
            pricePaise: _round50(weekday * (100 + weekendPct) / 100)));
      }

      session('morning', 'Morning', 390, 750, 1.0);
      if (afternoon) session('afternoon', 'Afternoon', 780, 1110, 0.9);
      session('full', 'Full day', 390, 1110, 1.7);
      if (amenities.contains(Amenity.floodlights)) {
        session('evening', 'Evening', 1110, 1350, 0.8);
      }

      const catalog = [
        ('leather', 'Leather ball', AddonKind.ball, 65000, 6),
        ('tennis', 'Tennis ball', AddonKind.ball, 12000, 12),
        ('umpire', 'Umpire', AddonKind.umpire, 150000, 2),
        ('scorer', 'Scorer', AddonKind.scorer, 80000, 1),
        ('water', 'Drinking water 20 L can', AddonKind.water, 6000, 10),
      ];
      for (final a in catalog) {
        if (!addonIds.contains(a.$1)) continue;
        s.addons.add(GroundAddon(
          id: '$id-${a.$1}',
          groundId: id,
          name: a.$2,
          kind: a.$3,
          pricePaise: a.$4,
          maxQty: a.$5,
        ));
      }
    }

    add(
      id: greenfieldId,
      name: 'Greenfield Cricket Ground',
      areaId: 'a-gachibowli',
      pitch: PitchType.turf,
      size: GroundSize.full,
      balls: {BallType.leather, BallType.tennis},
      amenities: {
        Amenity.floodlights,
        Amenity.washroom,
        Amenity.parking,
        Amenity.pavilion,
        Amenity.scoreboard,
      },
      rating: 4.7,
      ratings: 128,
      morningRupees: 8500,
      weekendPct: 30,
      afternoon: true,
      lat: 17.4401,
      lng: 78.3489,
      address: 'Plot 14, Financial District Road, Gachibowli, Hyderabad',
      description:
          'A well-kept turf wicket with a lush outfield, a proper pavilion and '
          'floodlights for evening games. Popular with weekend league teams.',
      addonIds: {'leather', 'tennis', 'umpire', 'scorer', 'water'},
    );
    add(
      id: 'g-deccan',
      name: 'Deccan Oval',
      areaId: 'a-kukatpally',
      pitch: PitchType.turf,
      size: GroundSize.full,
      balls: {BallType.leather},
      amenities: {
        Amenity.washroom,
        Amenity.parking,
        Amenity.pavilion,
        Amenity.drinkingWater,
      },
      rating: 4.5,
      ratings: 96,
      morningRupees: 7500,
      weekendPct: 25,
      afternoon: true,
      lat: 17.4948,
      lng: 78.3996,
      address: 'Survey 52, KPHB Colony Road, Kukatpally, Hyderabad',
      description:
          'Full-size oval with a consistent turf pitch that carries well. '
          'Quiet surroundings and ample parking.',
      addonIds: {'leather', 'umpire', 'scorer', 'water'},
    );
    add(
      id: 'g-lakeview',
      name: 'Lakeview Sports Arena',
      areaId: 'a-miyapur',
      pitch: PitchType.matting,
      size: GroundSize.full,
      balls: {BallType.leather, BallType.tennis},
      amenities: {Amenity.washroom, Amenity.parking, Amenity.drinkingWater},
      rating: 4.0,
      ratings: 58,
      morningRupees: 5000,
      weekendPct: 40,
      afternoon: true,
      lat: 17.4967,
      lng: 78.3534,
      address: 'Near Miyapur Lake, Hyderabad',
      description:
          'Matting wicket beside the lake with a breezy outfield. A good value '
          'option for practice matches and friendlies.',
      addonIds: {'leather', 'tennis', 'umpire', 'water'},
    );
    add(
      id: 'g-sunrise',
      name: 'Sunrise Cricket Park',
      areaId: 'a-uppal',
      pitch: PitchType.turf,
      size: GroundSize.full,
      balls: {BallType.leather},
      amenities: {Amenity.floodlights, Amenity.washroom, Amenity.parking, Amenity.scoreboard},
      rating: 4.2,
      ratings: 41,
      morningRupees: 6000,
      weekendPct: 30,
      afternoon: false,
      lat: 17.4058,
      lng: 78.5591,
      address: 'Stadium Road, Uppal, Hyderabad',
      description:
          'Turf wicket with floodlights and a manual scoreboard. Morning, full '
          'day and evening sessions only.',
      addonIds: {'leather', 'umpire', 'scorer', 'water'},
    );
    add(
      id: 'g-riverside',
      name: 'Riverside XI Ground',
      areaId: 'a-shamshabad',
      pitch: PitchType.turf,
      size: GroundSize.full,
      balls: {BallType.leather},
      amenities: {Amenity.parking, Amenity.pavilion, Amenity.drinkingWater, Amenity.firstAid},
      rating: 4.8,
      ratings: 33,
      morningRupees: 9000,
      weekendPct: 20,
      afternoon: true,
      lat: 17.2403,
      lng: 78.4294,
      address: 'Outer Ring Road exit 15, Shamshabad, Hyderabad',
      description:
          'A big outfield with long boundaries and a premium turf square. No '
          'floodlights, so games finish by evening.',
      addonIds: {'leather', 'umpire', 'scorer', 'water'},
    );
    add(
      id: 'g-heritage',
      name: 'Heritage Cricket Club Ground',
      areaId: 'a-secunderabad',
      pitch: PitchType.turf,
      size: GroundSize.full,
      balls: {BallType.leather, BallType.tennis},
      amenities: {
        Amenity.pavilion,
        Amenity.washroom,
        Amenity.scoreboard,
        Amenity.firstAid,
        Amenity.drinkingWater,
      },
      rating: 4.4,
      ratings: 112,
      morningRupees: 7000,
      weekendPct: 30,
      afternoon: true,
      lat: 17.4399,
      lng: 78.4983,
      address: 'Club Road, Secunderabad, Hyderabad',
      description:
          'A club ground with a long history, a classic pavilion and a true '
          'turf pitch.',
      addonIds: {'leather', 'tennis', 'umpire', 'scorer', 'water'},
    );
    add(
      id: 'g-hilltop',
      name: 'Hilltop Cricket Field',
      areaId: 'a-kondapur',
      pitch: PitchType.astro,
      size: GroundSize.full,
      balls: {BallType.leather, BallType.tennis},
      amenities: {
        Amenity.floodlights,
        Amenity.washroom,
        Amenity.parking,
        Amenity.drinkingWater,
      },
      rating: 3.9,
      ratings: 27,
      morningRupees: 6500,
      weekendPct: 35,
      afternoon: true,
      lat: 17.4616,
      lng: 78.3659,
      address: 'Hilltop Layout, Kondapur, Hyderabad',
      description:
          'Astro turf pitch that plays true in all weather, with floodlights '
          'for evening sessions.',
      addonIds: {'leather', 'tennis', 'umpire', 'water'},
    );
    add(
      id: 'g-eastside',
      name: 'Eastside Cricket Arena',
      areaId: 'a-lbnagar',
      pitch: PitchType.matting,
      size: GroundSize.mini,
      balls: {BallType.tennis, BallType.leather},
      amenities: {Amenity.washroom, Amenity.drinkingWater},
      rating: 3.6,
      ratings: 12,
      morningRupees: 5000,
      weekendPct: 40,
      afternoon: false,
      lat: 17.3457,
      lng: 78.5522,
      address: 'Nagole Road, LB Nagar, Hyderabad',
      description:
          'A compact ground with short boundaries, best for tennis-ball '
          'matches. Leather ball allowed with prior notice.',
      addonIds: {'tennis', 'leather', 'umpire', 'water'},
    );
  }

  // --------------------------------------------------------------- reviews

  static void _reviews(FakeStore s) {
    const pool = [
      ('Imran Shaikh', 5, 'Superb pitch and friendly staff. Will book again.'),
      ('Karthik Reddy', 4, 'Good outfield. Washrooms could be cleaner.'),
      ('Naveen Goud', 5, 'Best ground we have played at in the city.'),
      ('Pradeep Varma', 4, 'Value for money, easy parking.'),
      ('Faisal Ahmed', 3, 'Pitch was a bit slow but fine for practice.'),
      ('Santosh Yadav', 5, 'Owner was very helpful and the slot started on time.'),
      ('Vamsi Krishna', 4, 'Nice facilities. Booking process was smooth.'),
      ('Rakesh Naik', 3, 'Ground is good, but the pavilion needs repairs.'),
    ];
    var n = 0;
    for (final g in s.grounds) {
      final count = 3 + (n % 4); // 3..6
      for (var i = 0; i < count; i++) {
        final r = pool[(n + i) % pool.length];
        s.reviews.add(Review(
          id: 'seed-review-${g.id}-$i',
          groundId: g.id,
          userId: 'user-reviewer-${(n + i) % pool.length}',
          userName: r.$1,
          rating: r.$2,
          comment: r.$3,
          createdAt: s.now.subtract(Duration(days: 6 + i * 11 + n)),
        ));
      }
      n++;
    }
  }

  // ----------------------------------------------------------------- teams

  static void _teams(FakeStore s) {
    var phoneSeq = 0;
    TeamMember m(String id, String name, PlayerRole role,
            {TeamRole team = TeamRole.player,
            String bat = 'Right-hand bat',
            String bowl = ''}) =>
        TeamMember(
          // Fictional numbers and jerseys, stable per player.
          phone: '90000${(10000 + phoneSeq++).toString()}',
          jersey: 2 + (phoneSeq * 7) % 97,
          userId: id,
          name: name,
          role: team,
          primaryRole: role,
          battingStyle: bat,
          bowlingStyle: bowl,
        );

    final gladiators = [
      m(ravisId, ravisName, PlayerRole.allRounder,
          team: TeamRole.captain, bowl: 'Right-arm medium'),
      m('u-arjun', 'Arjun Reddy', PlayerRole.bat, team: TeamRole.vice),
      m('u-karthik', 'Karthik Sharma', PlayerRole.keeper),
      m('u-suresh', 'Suresh Naidu', PlayerRole.bat, bat: 'Left-hand bat'),
      m('u-pranav', 'Pranav Goud', PlayerRole.bat),
      m('u-rohit', 'Rohit Yadav', PlayerRole.allRounder, bowl: 'Right-arm off-spin'),
      m('u-sai', 'Sai Teja', PlayerRole.bat),
      m('u-venkat', 'Venkat Rao', PlayerRole.bowl, bowl: 'Right-arm fast'),
      m('u-imran', 'Imran Khan', PlayerRole.bowl, bowl: 'Left-arm orthodox'),
      m('u-naveen', 'Naveen Chowdary', PlayerRole.bowl, bowl: 'Right-arm medium-fast'),
      m('u-harsha', 'Harsha Vardhan', PlayerRole.allRounder, bowl: 'Leg-spin'),
      m('u-faisal', 'Mohammed Faisal', PlayerRole.bowl, bowl: 'Right-arm fast'),
      m('u-anil', 'Anil Kumar', PlayerRole.allRounder, bowl: 'Right-arm medium'),
      m('u-vikram', 'Vikram Singh', PlayerRole.bowl, bowl: 'Left-arm fast'),
    ];
    final strikers = [
      m('u-rahul', 'Rahul Varma', PlayerRole.bat, team: TeamRole.captain),
      m(ravisId, ravisName, PlayerRole.allRounder, bowl: 'Right-arm medium'),
      m('u-deepak', 'Deepak Reddy', PlayerRole.keeper, team: TeamRole.vice),
      m('u-manoj', 'Manoj Kumar', PlayerRole.bat),
      m('u-srikanth', 'Srikanth Goud', PlayerRole.bat, bat: 'Left-hand bat'),
      m('u-tarun', 'Tarun Patel', PlayerRole.allRounder, bowl: 'Off-spin'),
      m('u-abdul', 'Abdul Rahman', PlayerRole.bowl, bowl: 'Right-arm fast'),
      m('u-kiran', 'Kiran Babu', PlayerRole.bowl, bowl: 'Left-arm medium'),
      m('u-prasad', 'Prasad Rao', PlayerRole.bat),
      m('u-nikhil', 'Nikhil Joshi', PlayerRole.allRounder, bowl: 'Right-arm medium'),
      m('u-ajay', 'Ajay Chary', PlayerRole.bowl, bowl: 'Leg-spin'),
      m('u-ganesh', 'Ganesh Naik', PlayerRole.bowl, bowl: 'Right-arm fast'),
    ];

    s.teams.add(Team(
      id: gladiatorsId,
      name: 'Gachibowli Gladiators',
      captainId: ravisId,
      homeArea: 'Gachibowli',
      shortName: 'GG',
      joinCode: 'GLAD24',
      colour: 0xFF7A1F2B,
      accent: 0xFFE1A035,
      // "@demo" is not a real UPI handle, so nobody can be paid by mistake.
      upiId: 'gladiators@demo',
      upiPayeeName: ravisName,
      members: gladiators,
    ));
    s.teams.add(Team(
      id: strikersId,
      name: 'Kondapur Strikers',
      captainId: 'u-rahul',
      homeArea: 'Kondapur',
      shortName: 'KS',
      joinCode: 'KOND24',
      colour: 0xFF253A6C,
      accent: 0xFFE8682C,
      upiId: 'strikers@demo',
      upiPayeeName: 'Rahul Varma',
      members: strikers,
    ));
    // A team Ravi is not in yet, to try "Join with code".
    s.teams.add(Team(
      id: 'team-mavericks',
      name: 'Miyapur Mavericks',
      captainId: 'u-sandeep',
      homeArea: 'Miyapur',
      shortName: 'MM',
      joinCode: 'MIYA24',
      colour: 0xFF0F6E6E,
      accent: 0xFFF1E5CC,
      upiId: 'mavericks@demo',
      upiPayeeName: 'Sandeep Kulkarni',
      members: [
        m('u-sandeep', 'Sandeep Kulkarni', PlayerRole.bat, team: TeamRole.captain),
        m('u-yash', 'Yash Mehta', PlayerRole.bowl, bowl: 'Right-arm medium'),
      ],
    ));

    PlayingXi xi(String teamId, List<String> order, String captain, String keeper) {
      final entries = <PlayingXiEntry>[];
      for (var i = 0; i < order.length; i++) {
        entries.add(PlayingXiEntry(
          userId: order[i],
          battingOrder: i + 1,
          isCaptain: order[i] == captain,
          isKeeper: order[i] == keeper,
          isSubstitute: i >= 11,
        ));
      }
      return PlayingXi(teamId: teamId, entries: entries);
    }

    s.playingXis[gladiatorsId] = xi(
      gladiatorsId,
      [
        'u-arjun', 'u-suresh', ravisId, 'u-pranav', 'u-rohit', 'u-karthik',
        'u-harsha', 'u-venkat', 'u-imran', 'u-naveen', 'u-faisal', // starters
        'u-sai', 'u-anil', 'u-vikram', // substitutes
      ],
      ravisId,
      'u-karthik',
    );
    s.playingXis[strikersId] = xi(
      strikersId,
      [
        'u-rahul', 'u-srikanth', 'u-manoj', ravisId, 'u-tarun', 'u-deepak',
        'u-nikhil', 'u-abdul', 'u-kiran', 'u-ajay', 'u-ganesh', // starters
        'u-prasad', // substitute
      ],
      'u-rahul',
      'u-deepak',
    );
  }

  // -------------------------------------------------------------- fixtures

  static void _fixtures(FakeStore s) {
    final today = dateOnly(s.now);
    final ground = s.groundById(greenfieldId);
    Fixture f(String id, String opponent, int days,
        {FixtureStatus status = FixtureStatus.confirmed, bool home = true}) {
      final d = today.add(Duration(days: days));
      return Fixture(
        id: id,
        teamId: gladiatorsId,
        opponent: opponent,
        startAt: DateTime(d.year, d.month, d.day, 7),
        venueName: ground.name,
        venueAddress: ground.address,
        mapLink:
            'https://www.google.com/maps/search/?api=1&query=${ground.lat},${ground.lng}',
        venueId: ground.id,
        feePaise: rupees(400),
        isHome: home,
        status: status,
      );
    }

    s.fixtures.addAll([
      f('match-past', 'Manikonda Royals', -8, home: false),
      f('match-next', 'Jubilee Hills Warriors', 6),
      f('match-later', 'Secunderabad Kings', 13, status: FixtureStatus.pending),
    ]);
    // Ravi and Vikram have not replied yet.
    s.availability['match-next'] = {
      for (final id in [
        'u-arjun', 'u-karthik', 'u-suresh', 'u-pranav', 'u-rohit', 'u-sai',
        'u-venkat', 'u-imran', 'u-naveen',
      ])
        id: Rsvp.available,
      'u-harsha': Rsvp.maybe,
      'u-anil': Rsvp.maybe,
      'u-faisal': Rsvp.out,
    };
  }

  // ------------------------------------------------------------------ fees

  static void _dues(FakeStore s) {
    final paidOn = dateOnly(s.now).subtract(const Duration(days: 6));
    final squad = s.teams.firstWhere((t) => t.id == gladiatorsId);
    final played = s.playingXis[gladiatorsId]!.starters;
    const unpaid = {ravisId, 'u-pranav', 'u-imran'};
    for (final e in played) {
      s.dues.add(FeeDue(
        id: 'due-${e.userId}',
        teamId: gladiatorsId,
        playerId: e.userId,
        playerName: squad.memberById(e.userId)!.name,
        description: 'Match fee vs Manikonda Royals',
        amountPaise: rupees(400),
        fixtureId: 'match-past',
        paidOn: unpaid.contains(e.userId) ? null : paidOn,
      ));
    }
  }

  // ---------------------------------------------------------------- blocks

  static void _blocks(FakeStore s) {
    final today = dateOnly(s.now);
    s.blocks.add(BlockedSession(
      id: 'seed-block-1',
      groundId: greenfieldId,
      date: today.add(const Duration(days: 9)),
      sessionTemplateId: '$greenfieldId-morning',
      reason: 'Pitch maintenance',
    ));
    s.blocks.add(BlockedSession(
      id: 'seed-block-2',
      groundId: greenfieldId,
      date: today.add(const Duration(days: 10)),
      sessionTemplateId: '$greenfieldId-afternoon',
      reason: 'Pitch maintenance',
    ));
  }

  // -------------------------------------------------------------- bookings

  static List<BookingAddon> _addons(FakeStore s, String groundId, Map<String, int> qty) {
    final result = <BookingAddon>[];
    qty.forEach((key, q) {
      final a = s.addons.firstWhere((a) => a.id == '$groundId-$key');
      result.add(BookingAddon(
          addonId: a.id, name: a.name, qty: q, unitPricePaise: a.pricePaise));
    });
    return result;
  }

  /// A creation time before [date], but never in the future.
  static DateTime _createdBefore(FakeStore s, DateTime date, int days) {
    final candidate = date.subtract(Duration(days: days));
    final latest = s.now.subtract(const Duration(days: 2));
    return candidate.isBefore(latest) ? candidate : latest;
  }

  static Booking _cancel(Booking b, DateTime cancelledAt) {
    final refund = refundForPlayerCancellation(
      sessionPaise: b.sessionPricePaise,
      addonsPaise: b.addonsPaise,
      startAt: b.startAt,
      now: cancelledAt,
    ).refundPaise;
    return b.copyWith(
        status: BookingStatus.cancelled, cancelledAt: cancelledAt, refundPaise: refund);
  }

  static void _ravisBookings(FakeStore s) {
    final today = dateOnly(s.now);

    Booking make(
      String groundId,
      String key,
      DateTime date,
      BookingStatus status, {
      Map<String, int> addons = const {},
      BallType ball = BallType.leather,
      String teamId = gladiatorsId,
      String teamName = 'Gachibowli Gladiators',
    }) {
      final ground = s.groundById(groundId);
      return s.buildBooking(
        ground: ground,
        template: s.templateById('$groundId-$key'),
        date: date,
        teamId: teamId,
        teamName: teamName,
        userId: ravisId,
        phone: '9876500001',
        status: status,
        source: BookingSource.app,
        ballType: ball,
        addons: _addons(s, groundId, addons),
        createdAt: _createdBefore(s, date, 6),
        paymentMode: PaymentMode.upi,
      );
    }

    // Upcoming: the next Saturday (strictly after today), Greenfield Morning.
    var daysToSat = (DateTime.saturday - today.weekday) % 7;
    if (daysToSat == 0) daysToSat = 7;
    s.bookings.add(make(
      greenfieldId,
      'morning',
      today.add(Duration(days: daysToSat)),
      BookingStatus.confirmed,
      addons: {'leather': 2, 'water': 2},
    ));

    // Completed (the Greenfield one is added with the owner's list below so it
    // can be reviewed). Two more elsewhere.
    s.bookings.add(make('g-deccan', 'afternoon', today.subtract(const Duration(days: 15)),
        BookingStatus.completed,
        addons: {'umpire': 1}));
    s.bookings.add(make('g-hilltop', 'morning', today.subtract(const Duration(days: 22)),
        BookingStatus.completed,
        teamId: strikersId, teamName: 'Kondapur Strikers'));

    // Cancelled with a partial refund: cancelled 36 h before start.
    final lakeview = make('g-lakeview', 'morning', today.subtract(const Duration(days: 3)),
        BookingStatus.confirmed,
        addons: {'water': 3});
    s.bookings.add(_cancel(lakeview, lakeview.startAt.subtract(const Duration(hours: 36))));
  }

  static void _greenfieldBookings(FakeStore s) {
    final today = dateOnly(s.now);
    final ground = s.groundById(greenfieldId);
    final templates = s.templatesFor(greenfieldId);

    // offset, session, source, status, team, optional add-ons
    const entries = <_Entry>[
      _Entry(-27, 'morning', false, 'completed', 'Banjara Blasters'),
      _Entry(-26, 'afternoon', true, 'completed', 'Jubilee Hills CC'),
      _Entry(-24, 'full', false, 'completed', 'Madhapur Mavericks'),
      _Entry(-23, 'evening', false, 'completed', 'Hitech Hawks'),
      _Entry(-21, 'morning', true, 'completed', 'Nizam Knights'),
      _Entry(-20, 'morning', false, 'completed', 'Charminar Cricketers'),
      _Entry(-18, 'full', false, 'cancelled', 'Manikonda Warriors'),
      _Entry(-17, 'morning', false, 'completed', 'Tolichowki Titans'),
      _Entry(-15, 'afternoon', true, 'completed', 'Kothapet Kings'),
      _Entry(-14, 'morning', false, 'completed', 'Banjara Blasters'),
      _Entry(-13, 'evening', false, 'noShow', 'Hitech Hawks'),
      _Entry(-12, 'full', true, 'completed', 'Jubilee Hills CC'),
      _Entry(-10, 'morning', false, 'completed', 'Madhapur Mavericks'),
      _Entry(-8, 'morning', false, 'completed', 'Gachibowli Gladiators', ravi: true),
      _Entry(-7, 'evening', true, 'completed', 'Charminar Cricketers'),
      _Entry(-6, 'full', false, 'completed', 'Begumpet Bulls'),
      _Entry(-4, 'morning', false, 'cancelled', 'Manikonda Warriors'),
      _Entry(-3, 'morning', false, 'completed', 'Tolichowki Titans'),
      _Entry(-1, 'evening', false, 'completed', 'Hitech Hawks'),
      _Entry(0, 'morning', false, 'confirmed', 'Madhapur Mavericks'),
      _Entry(0, 'afternoon', false, 'confirmed', 'Banjara Blasters'),
      _Entry(0, 'evening', true, 'confirmed', 'Jubilee Hills CC'),
      _Entry(1, 'morning', false, 'confirmed', 'Nizam Knights'),
      _Entry(2, 'afternoon', false, 'confirmed', 'Charminar Cricketers'),
      _Entry(3, 'full', true, 'confirmed', 'Begumpet Bulls'),
      _Entry(4, 'evening', false, 'confirmed', 'Hitech Hawks'),
      _Entry(7, 'afternoon', false, 'confirmed', 'Tolichowki Titans'),
      _Entry(11, 'full', false, 'confirmed', 'Banjara Blasters'),
      _Entry(12, 'morning', false, 'confirmed', 'Madhapur Mavericks'),
    ];

    var idx = 0;
    for (final e in entries) {
      idx++;
      final date = today.add(Duration(days: e.offset));
      final template = templates.firstWhere((t) => t.id == '$greenfieldId-${e.session}');

      // Skip entries that clash with Ravi's booking or a block.
      var clash = false;
      for (final b in s.bookings) {
        if (b.groundId == greenfieldId &&
            b.blocksSession &&
            isSameDay(b.date, date) &&
            s.templateById(b.sessionTemplateId).overlaps(template)) {
          clash = true;
        }
      }
      for (final bl in s.blocks) {
        if (bl.groundId == greenfieldId && isSameDay(bl.date, date)) {
          if (bl.isWholeDay || s.templateById(bl.sessionTemplateId!).overlaps(template)) {
            clash = true;
          }
        }
      }
      if (clash) continue;

      final offline = e.offline;
      final status = BookingStatus.values.firstWhere((v) => v.name == e.status);
      final addons = idx % 3 == 0
          ? _addons(s, greenfieldId, {'water': 2})
          : idx % 4 == 0
              ? _addons(s, greenfieldId, {'leather': 1, 'umpire': 1})
              : <BookingAddon>[];
      final booking = s.buildBooking(
        ground: ground,
        template: template,
        date: date,
        teamId: e.ravi ? gladiatorsId : null,
        teamName: e.team,
        userId: e.ravi ? ravisId : 'user-team-$idx',
        phone: e.ravi ? '9876500001' : '98765${(40000 + idx * 37).toString()}',
        status: status == BookingStatus.cancelled ? BookingStatus.confirmed : status,
        source: offline ? BookingSource.ownerManual : BookingSource.app,
        ballType: BallType.leather,
        addons: offline ? const [] : addons,
        createdAt: _createdBefore(s, date, 3 + idx % 5),
        paymentMode: offline
            ? (idx.isEven ? PaymentMode.cash : PaymentMode.upi)
            : PaymentMode.upi,
        amountCollectedPaise: null,
      );
      var result = booking;
      if (offline) {
        result = Booking(
          id: booking.id,
          groundId: booking.groundId,
          groundName: booking.groundName,
          teamId: null,
          teamName: booking.teamName,
          bookedByUserId: ownerId,
          contactPhone: booking.contactPhone,
          sessionTemplateId: booking.sessionTemplateId,
          sessionName: booking.sessionName,
          date: booking.date,
          startAt: booking.startAt,
          endAt: booking.endAt,
          status: booking.status,
          source: booking.source,
          ballType: booking.ballType,
          addons: booking.addons,
          sessionPricePaise: booking.sessionPricePaise,
          addonsPaise: 0,
          convenienceFeePaise: 0,
          totalPaise: booking.sessionPricePaise,
          commissionPaise: 0,
          ownerAmountPaise: booking.sessionPricePaise,
          createdAt: booking.createdAt,
          paymentMode: booking.paymentMode,
          amountCollectedPaise: booking.sessionPricePaise,
        );
      }
      if (status == BookingStatus.cancelled) {
        // Cancelled 3 days before the session: 100% refund by the default rules.
        result = _cancel(result, result.startAt.subtract(const Duration(days: 3)));
      }
      s.bookings.add(result);

      if (e.ravi) {
        // Ravi's reviewed completed booking.
        s.reviews.add(Review(
          id: 'seed-review-ravi',
          groundId: greenfieldId,
          userId: ravisId,
          userName: ravisName,
          bookingId: result.id,
          rating: 5,
          comment: 'Great turf and well organised. Floodlights are a bonus.',
          createdAt: s.now.subtract(const Duration(days: 7)),
        ));
      }
    }
  }

  // --------------------------------------------------------------- payouts

  static void _payouts(FakeStore s) {
    final today = dateOnly(s.now);
    // Four weekly periods ending yesterday: [-28..-22], [-21..-15], [-14..-8], [-7..-1].
    for (var w = 4; w >= 1; w--) {
      final start = today.subtract(Duration(days: 7 * w));
      final end = start.add(const Duration(days: 6));
      final included = s.bookings.where((b) =>
          b.groundId == greenfieldId &&
          b.source == BookingSource.app &&
          (b.status == BookingStatus.completed || b.status == BookingStatus.noShow) &&
          !b.date.isBefore(start) &&
          !b.date.isAfter(end));
      final gross = included.fold<int>(0, (a, b) => a + b.baseAmountPaise);
      final commission = included.fold<int>(0, (a, b) => a + b.commissionPaise);
      s.payouts.add(Payout(
        id: 'payout-w$w',
        groundId: greenfieldId,
        periodStart: start,
        periodEnd: end,
        grossPaise: gross,
        commissionPaise: commission,
        netPaise: gross - commission,
        status: w == 1 ? PayoutStatus.pending : PayoutStatus.paid,
        paidOn: w == 1 ? null : end.add(const Duration(days: 3)),
        bookingIds: included.map((b) => b.id).toList(),
      ));
    }
  }
}

class _Entry {
  const _Entry(this.offset, this.session, this.offline, this.status, this.team,
      {this.ravi = false});
  final int offset;
  final String session;
  final bool offline;
  final String status;
  final String team;
  final bool ravi;
}
