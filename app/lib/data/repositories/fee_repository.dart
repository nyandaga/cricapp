import '../models/fee_due.dart';

abstract class FeeRepository {
  /// Newest first.
  Future<List<FeeDue>> getDues(String teamId);

  /// Charges each player in [players] (userId -> name). A player already
  /// charged for [fixtureId] is skipped. Returns how many dues were created.
  Future<int> raise({
    required String teamId,
    required Map<String, String> players,
    required String description,
    required int amountPaise,
    String? fixtureId,
  });

  Future<void> setPaid(String dueId, {required bool paid});
}
