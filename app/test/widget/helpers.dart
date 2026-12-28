import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cricnation/app.dart';
import 'package:cricnation/providers/link_provider.dart';
import 'package:cricnation/providers/repository_providers.dart';

/// Fixed "now" so seed data and availability are deterministic:
/// Monday 21 Dec 2026, 09:00.
final testNow = DateTime(2026, 12, 21, 9);

/// Links the app tries to open are recorded in [opened] instead of leaving
/// the app; [canOpen] false acts like a phone with no app for the link.
Future<void> pumpApp(WidgetTester tester,
    {List<Uri>? opened,
    bool canOpen = true,
    List<Override> overrides = const []}) async {
  tester.view.physicalSize = const Size(1000, 2200);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      ...overrides,
      clockProvider.overrideWithValue(() => testNow),
      linkOpenerProvider.overrideWithValue((uri) async {
        opened?.add(uri);
        return canOpen;
      }),
    ],
    child: const CricNationApp(),
  ));
  await tester.pumpAndSettle();
}

/// Logs in through the real login + OTP screens.
Future<void> login(WidgetTester tester, {String phone = '9876543210'}) async {
  await tester.enterText(find.byKey(const Key('phone-field')), phone);
  await tester.tap(find.byKey(const Key('login-continue')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('otp-field')), '123456');
  await tester.tap(find.byKey(const Key('otp-verify')));
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  if (finder.evaluate().isEmpty) {
    // Lazily built list items below the fold: scroll the page until built.
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find
          .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down)
          .hitTestable()
          .first,
      maxScrolls: 80,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
