import '../models/payout.dart';

abstract class PayoutRepository {
  Future<List<Payout>> getPayouts(String groundId);
  Future<Payout> getPayout(String id);
}
