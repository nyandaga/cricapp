import '../data/models/fixture.dart';
import '../data/models/playing_xi.dart';

/// Starting point for a match XI: the default XI without players marked Out.
PlayingXi draftMatchXi(
    PlayingXi base, String fixtureId, Map<String, Rsvp> answers) {
  var xi = PlayingXi(
      teamId: base.teamId, fixtureId: fixtureId, entries: base.entries);
  for (final e in base.entries) {
    if (answers[e.userId] == Rsvp.out) xi = xi.without(e.userId);
  }
  return xi;
}

/// Available first, then maybe, no reply and out.
int replyRank(Rsvp? r) => switch (r) {
      Rsvp.available => 0,
      Rsvp.maybe => 1,
      null => 2,
      Rsvp.out => 3,
    };
