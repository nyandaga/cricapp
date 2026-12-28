import '../data/models/team.dart';

/// Text of every WhatsApp message the team screens send.
String inviteMessage(Team team) =>
    'Join ${team.name} on CricNation.\n'
    'Open the app, go to Teams > Join with code, and enter ${team.joinCode}.';

String greetingMessage(Team team, String playerName) =>
    'Hi ${playerName.split(' ').first}, this is ${team.name}.';
