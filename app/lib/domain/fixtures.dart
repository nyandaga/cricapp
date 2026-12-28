import '../core/utils/dates.dart';
import '../data/models/fixture.dart';

/// Matches today or later, soonest first.
List<Fixture> upcomingFixtures(List<Fixture> all, DateTime now) {
  final today = dateOnly(now);
  return all.where((f) => !f.startAt.isBefore(today)).toList()
    ..sort((a, b) => a.startAt.compareTo(b.startAt));
}

/// Earlier matches, most recent first.
List<Fixture> pastFixtures(List<Fixture> all, DateTime now) {
  final today = dateOnly(now);
  return all.where((f) => f.startAt.isBefore(today)).toList()
    ..sort((a, b) => b.startAt.compareTo(a.startAt));
}

/// The next match still on.
Fixture? nextFixture(List<Fixture> all, DateTime now) {
  for (final f in upcomingFixtures(all, now)) {
    if (f.status != FixtureStatus.declined) return f;
  }
  return null;
}

class ReplyCounts {
  const ReplyCounts(this.available, this.maybe, this.out, this.noReply);
  final int available;
  final int maybe;
  final int out;
  final int noReply;
}

/// Counts over the current squad; answers from removed players are ignored.
ReplyCounts countReplies(
    Iterable<String> memberIds, Map<String, Rsvp> answers) {
  var available = 0, maybe = 0, out = 0, none = 0;
  for (final id in memberIds) {
    switch (answers[id]) {
      case Rsvp.available:
        available++;
      case Rsvp.maybe:
        maybe++;
      case Rsvp.out:
        out++;
      case null:
        none++;
    }
  }
  return ReplyCounts(available, maybe, out, none);
}
