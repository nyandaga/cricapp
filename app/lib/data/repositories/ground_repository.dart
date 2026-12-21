import '../models/area.dart';
import '../models/ground.dart';
import '../models/ground_addon.dart';
import '../models/pricing_rule.dart';
import '../models/review.dart';
import '../models/session_template.dart';

abstract class GroundRepository {
  Future<List<Area>> getAreas();
  Future<List<Ground>> getGrounds();
  Future<Ground> getGround(String id);
  Future<List<SessionTemplate>> getSessionTemplates(String groundId);
  Future<List<PricingRule>> getPricingRules(String groundId);
  Future<List<GroundAddon>> getAddons(String groundId);
  Future<List<Review>> getReviews(String groundId);

  /// Owner edits.
  Future<void> updateGround(Ground ground);
  Future<void> updatePrice(String sessionTemplateId, DayType dayType, int pricePaise);
  Future<void> updateAddon(GroundAddon addon);
}
