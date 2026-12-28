import '../../core/utils/dates.dart';
import '../models/fee_due.dart';
import '../repositories/exceptions.dart';
import '../repositories/fee_repository.dart';
import 'fake_store.dart';

class FakeFeeRepository implements FeeRepository {
  FakeFeeRepository(this._s);
  final FakeStore _s;

  @override
  Future<List<FeeDue>> getDues(String teamId) async {
    await _s.wait(0.5);
    return _s.dues.reversed.where((d) => d.teamId == teamId).toList();
  }

  @override
  Future<int> raise({
    required String teamId,
    required Map<String, String> players,
    required String description,
    required int amountPaise,
    String? fixtureId,
  }) async {
    await _s.wait();
    if (amountPaise <= 0) {
      throw const RuleViolationException('Enter an amount above zero.');
    }
    var created = 0;
    for (final p in players.entries) {
      final charged = fixtureId != null &&
          _s.dues.any((d) => d.fixtureId == fixtureId && d.playerId == p.key);
      if (charged) continue;
      _s.dues.add(FeeDue(
        id: _s.nextId('due'),
        teamId: teamId,
        playerId: p.key,
        playerName: p.value,
        description: description,
        amountPaise: amountPaise,
        fixtureId: fixtureId,
      ));
      created++;
    }
    return created;
  }

  @override
  Future<void> setPaid(String dueId, {required bool paid}) async {
    await _s.wait(0.5);
    final i = _s.dues.indexWhere((d) => d.id == dueId);
    if (i < 0) throw const NotFoundException('Fee');
    _s.dues[i] = _s.dues[i].withPaidOn(paid ? dateOnly(_s.now) : null);
  }
}
