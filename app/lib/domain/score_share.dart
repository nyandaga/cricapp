import '../data/models/match_scoring.dart';
import 'scoring.dart';

/// The score as a message for the team group.
String scoreMessage(MatchScoring m, MatchState state,
    {required String homeName, required String awayName}) {
  String team(bool home) => home ? homeName : awayName;
  final result =
      matchResult(m, state, homeName: homeName, awayName: awayName);
  return [
    '$homeName vs $awayName (${m.overs} overs)',
    for (var i = 0; i < state.innings.length; i++)
      '${team(m.homeBats(i))}: ${scoreText(state.innings[i])}',
    if (result != null) result.text,
  ].join('\n');
}
