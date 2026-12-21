import '../models/area.dart';
import '../models/ground.dart';
import '../models/ground_addon.dart';
import '../models/pricing_rule.dart';
import '../models/review.dart';
import '../models/session_template.dart';
import '../repositories/ground_repository.dart';
import 'fake_store.dart';

class FakeGroundRepository implements GroundRepository {
  FakeGroundRepository(this._s);
  final FakeStore _s;

  @override
  Future<List<Area>> getAreas() async {
    await _s.wait(0.5);
    return List.of(_s.areas);
  }

  @override
  Future<List<Ground>> getGrounds() async {
    await _s.wait();
    return List.of(_s.grounds);
  }

  @override
  Future<Ground> getGround(String id) async {
    await _s.wait(0.5);
    return _s.groundById(id);
  }

  @override
  Future<List<SessionTemplate>> getSessionTemplates(String groundId) async {
    await _s.wait(0.5);
    return _s.templatesFor(groundId);
  }

  @override
  Future<List<PricingRule>> getPricingRules(String groundId) async {
    await _s.wait(0.5);
    return _s.rulesFor(groundId);
  }

  @override
  Future<List<GroundAddon>> getAddons(String groundId) async {
    await _s.wait(0.5);
    return _s.addons.where((a) => a.groundId == groundId).toList();
  }

  @override
  Future<List<Review>> getReviews(String groundId) async {
    await _s.wait(0.5);
    return _s.reviews.where((r) => r.groundId == groundId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> updateGround(Ground ground) async {
    await _s.wait(0.5);
    final i = _s.grounds.indexWhere((g) => g.id == ground.id);
    if (i >= 0) _s.grounds[i] = ground;
  }

  @override
  Future<void> updatePrice(
      String sessionTemplateId, DayType dayType, int pricePaise) async {
    await _s.wait(0.5);
    final i = _s.pricingRules.indexWhere(
        (r) => r.sessionTemplateId == sessionTemplateId && r.dayType == dayType);
    if (i >= 0) {
      _s.pricingRules[i] = _s.pricingRules[i].copyWith(pricePaise: pricePaise);
    }
  }

  @override
  Future<void> updateAddon(GroundAddon addon) async {
    await _s.wait(0.5);
    final i = _s.addons.indexWhere((a) => a.id == addon.id);
    if (i >= 0) _s.addons[i] = addon;
  }
}
