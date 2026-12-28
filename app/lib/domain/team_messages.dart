import '../core/utils/dates.dart';
import '../data/models/fixture.dart';
import '../data/models/team.dart';

/// Text of every WhatsApp message the team screens send.
String inviteMessage(Team team) =>
    'Join ${team.name} on CricNation.\n'
    'Open the app, go to Teams > Join with code, and enter ${team.joinCode}.';

String greetingMessage(Team team, String playerName) =>
    'Hi ${playerName.split(' ').first}, this is ${team.name}.';

String _matchLine(Team team, Fixture f) =>
    '${team.name} vs ${f.opponent}, ${formatDay(f.startAt)} '
    '${formatMinutes(f.startAt.hour * 60 + f.startAt.minute)} at ${f.venueName}';

String pollMessage(Team team, Fixture f) => '${_matchLine(team, f)} (${f.format}).\n'
    'Are you available? Reply YES, NO or MAYBE.';

String nudgeMessage(Team team, Fixture f, String playerName) =>
    'Hi ${playerName.split(' ').first}, are you available for '
    '${_matchLine(team, f)}? Reply YES, NO or MAYBE.';
