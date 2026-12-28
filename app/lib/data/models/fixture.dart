enum FixtureStatus {
  confirmed('Confirmed'),
  pending('Awaiting opponent'),
  declined('Declined');

  const FixtureStatus(this.label);
  final String label;
}

/// A player's answer for one match; no entry means no reply yet.
enum Rsvp {
  available('Available'),
  maybe('Maybe'),
  out('Out');

  const Rsvp(this.label);
  final String label;
}

enum MatchResult {
  won('Won'),
  lost('Lost'),
  tied('Tied'),
  noResult('No result');

  const MatchResult(this.label);
  final String label;
}

/// A team's match. Named "fixture" because `Match` is taken by `dart:core`.
class Fixture {
  const Fixture({
    required this.id,
    required this.teamId,
    required this.opponent,
    required this.startAt,
    required this.venueName,
    this.venueAddress = '',
    this.mapLink = '',
    this.format = 'T20',
    this.feePaise = 0,
    this.isHome = true,
    this.status = FixtureStatus.confirmed,
    this.venueId,
    this.bookingId,
    this.result,
  });

  final String id;
  final String teamId;
  final String opponent;
  final DateTime startAt;
  final String venueName;
  final String venueAddress;
  final String mapLink;
  final String format;

  /// Match fee per player.
  final int feePaise;
  final bool isHome;
  final FixtureStatus status;

  /// CricNation ground or saved team ground, if the venue is one.
  final String? venueId;

  /// The ground booking this match was created from.
  final String? bookingId;

  /// Set after the match is played.
  final MatchResult? result;

  Fixture copyWith({String? id, FixtureStatus? status}) =>
      _copy(id ?? this.id, status ?? this.status, result);

  /// A null [value] clears the result.
  Fixture withResult(MatchResult? value) => _copy(id, status, value);

  Fixture _copy(String id, FixtureStatus status, MatchResult? result) =>
      Fixture(
        id: id,
        teamId: teamId,
        opponent: opponent,
        startAt: startAt,
        venueName: venueName,
        venueAddress: venueAddress,
        mapLink: mapLink,
        format: format,
        feePaise: feePaise,
        isHome: isHome,
        status: status,
        venueId: venueId,
        bookingId: bookingId,
        result: result,
      );
}
