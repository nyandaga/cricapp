import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cricnation/data/local/data_storage.dart';
import 'package:cricnation/providers/repository_providers.dart';

import 'helpers.dart';
import 'teams_profile_test.dart' show openTab;

class MemoryStorage implements DataStorage {
  @override
  String? saved;

  @override
  Future<void> save(String data) async => saved = data;

  @override
  Future<void> clear() async => saved = null;
}

String playerName(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('player-name'))).data!;

void main() {
  testWidgets('details survive a restart and can be reset', (tester) async {
    final storage = MemoryStorage();
    final overrides = [dataStorageProvider.overrideWithValue(storage)];

    await pumpApp(tester, overrides: overrides);
    await login(tester);
    await tapKey(tester, 'edit-profile');
    await tester.enterText(find.byKey(const Key('profile-name')), 'Ravi K');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapKey(tester, 'save-profile');
    expect(storage.saved, isNotNull);

    // A fresh app, as after closing it.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, overrides: overrides);
    await login(tester);
    expect(playerName(tester), 'Ravi K');

    await openTab(tester, 'Profile');
    await tapKey(tester, 'reset-data');
    await tapKey(tester, 'confirm-reset');
    expect(storage.saved, isNull);
    await openTab(tester, 'Home');
    expect(playerName(tester), 'Ravi Kumar');
  });
}
