import '../core/utils/dates.dart';
import '../core/utils/money.dart';
import '../data/models/fee_due.dart';
import '../data/models/fixture.dart';
import '../data/models/playing_xi.dart';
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

String teamSheetMessage(Team team, Fixture f, PlayingXi xi) {
  String name(PlayingXiEntry e) =>
      team.memberById(e.userId)?.name ?? 'Unknown player';
  String tags(PlayingXiEntry e) =>
      '${e.isCaptain ? ' (C)' : ''}${e.isKeeper ? ' (WK)' : ''}';
  return [
    '${_matchLine(team, f)} (${f.format}).',
    '',
    'Playing XI:',
    for (final e in xi.starters) '${e.battingOrder}. ${name(e)}${tags(e)}',
    if (xi.substitutes.isNotEmpty)
      'Substitutes: ${xi.substitutes.map(name).join(', ')}',
    '',
    'Please report 45 minutes before the start.',
    if (f.mapLink.isNotEmpty) f.mapLink,
  ].join('\n');
}

String feeReminderMessage(Team team, FeeDue due) => [
      'Hi ${due.playerName.split(' ').first}, ${formatPaise(due.amountPaise)} '
          'is due to ${team.name} for ${due.description}.',
      if (team.upiId.isNotEmpty)
        'Pay by UPI to ${team.upiId}'
            '${team.upiPayeeName.isEmpty ? '' : ' (${team.upiPayeeName})'}.',
    ].join('\n');

String locationMessage(String name, String address, String link) =>
    [name, if (address.isNotEmpty) address, link].join('\n');
