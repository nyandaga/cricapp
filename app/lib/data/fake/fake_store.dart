import '../../core/config/business_config.dart';
import '../../core/utils/dates.dart';
import '../../domain/pricing.dart';
import '../models/area.dart';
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
import '../models/session_template.dart';
import '../models/team.dart';
import '../models/team_ground.dart';
import '../repositories/exceptions.dart';

/// In-memory data shared by all Fake* repositories, so that a booking made in
/// the player flow shows up in owner mode (and a block in owner mode hides the
/// session from players). Resets on app restart.
class FakeStore {
  FakeStore({
    DateTime Function()? clock,
    this.latency = const Duration(milliseconds: 300),
  }) : clock = clock ?? DateTime.now;

  final DateTime Function() clock;

  /// Artificial delay for every call so loading states are real.
  final Duration latency;

  final List<Area> areas = [];
  final List<Ground> grounds = [];
  final List<SessionTemplate> templates = [];
  final List<PricingRule> pricingRules = [];
  final List<GroundAddon> addons = [];
  final List<Review> reviews = [];
  final List<Booking> bookings = [];
  final List<BlockedSession> blocks = [];
  final List<Payout> payouts = [];
  final List<Team> teams = [];
  final Map<String, PlayingXi> playingXis = {};
  final List<Fixture> fixtures = [];
  final Map<String, PlayingXi> matchXis = {};
  final List<FeeDue> dues = [];
  final List<TeamGround> teamGrounds = [];

  /// fixtureId -> userId -> answer.
  final Map<String, Map<String, Rsvp>> availability = {};
  final Map<String, Preference> preferences = {};
  final Map<String, PlayerProfile> profiles = {};
  final List<MatchPerformance> performances = [];
  final Map<String, MatchScoring> scorings = {};

  int _bookingSeq = 100;
  int _idSeq = 0;

  DateTime get now => clock();

  Future<void> wait([double factor = 1]) =>
      Future<void>.delayed(latency * factor);

  String nextId(String prefix) => '$prefix-${++_idSeq}';

  String nextBookingId() {
    final n = now;
    final yy = (n.year % 100).toString().padLeft(2, '0');
    final mm = n.month.toString().padLeft(2, '0');
    final seq = (++_bookingSeq).toString().padLeft(4, '0');
    return 'CN-$yy$mm-$seq';
  }

  Ground groundById(String id) => grounds.firstWhere(
        (g) => g.id == id,
        orElse: () => throw const NotFoundException('Ground'),
      );

  SessionTemplate templateById(String id) => templates.firstWhere(
        (t) => t.id == id,
        orElse: () => throw const NotFoundException('Session'),
      );

  List<SessionTemplate> templatesFor(String groundId) =>
      templates.where((t) => t.groundId == groundId).toList();

  List<PricingRule> rulesFor(String groundId) {
    final ids = templatesFor(groundId).map((t) => t.id).toSet();
    return pricingRules.where((r) => ids.contains(r.sessionTemplateId)).toList();
  }

  /// Marks unpaid bookings as expired after the payment hold.
  void expireStale() {
    final limit = now.subtract(const Duration(minutes: BusinessConfig.paymentHoldMinutes));
    for (var i = 0; i < bookings.length; i++) {
      final b = bookings[i];
      if (b.status == BookingStatus.pendingPayment && b.createdAt.isBefore(limit)) {
        bookings[i] = b.copyWith(status: BookingStatus.expired);
      }
    }
  }

  int indexOfBooking(String id) {
    final i = bookings.indexWhere((b) => b.id == id);
    if (i < 0) throw const NotFoundException('Booking');
    return i;
  }

  /// Builds a booking with prices from the pricing rules and domain rules.
  Booking buildBooking({
    required Ground ground,
    required SessionTemplate template,
    required DateTime date,
    required String? teamId,
    required String teamName,
    required String userId,
    required String phone,
    required BookingStatus status,
    required BookingSource source,
    required BallType ballType,
    List<BookingAddon> addons = const [],
    DateTime? createdAt,
    String? id,
    PaymentMode? paymentMode,
    int? amountCollectedPaise,
    int? sessionPriceOverride,
  }) {
    final day = dateOnly(date);
    final rules = rulesFor(ground.id);
    final session =
        sessionPriceOverride ?? sessionPriceFor(rules, template.id, day) ?? 0;
    final price = priceBooking(sessionPaise: session, addons: addons, source: source);
    return Booking(
      id: id ?? nextBookingId(),
      groundId: ground.id,
      groundName: ground.name,
      teamId: teamId,
      teamName: teamName,
      bookedByUserId: userId,
      contactPhone: phone,
      sessionTemplateId: template.id,
      sessionName: template.name,
      date: day,
      startAt: template.startOn(day),
      endAt: template.endOn(day),
      status: status,
      source: source,
      ballType: ballType,
      addons: addons,
      sessionPricePaise: price.sessionPaise,
      addonsPaise: price.addonsPaise,
      convenienceFeePaise: price.feePaise,
      totalPaise: price.totalPaise,
      commissionPaise: price.commissionPaise,
      ownerAmountPaise: price.ownerAmountPaise,
      createdAt: createdAt ?? now,
      paymentMode: paymentMode,
      amountCollectedPaise: amountCollectedPaise,
    );
  }
}
