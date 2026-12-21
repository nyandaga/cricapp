import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cricnation/app.dart';

void main() {
  testWidgets('wrong OTP shows an error, right OTP reaches Home, then browse grounds',
      (tester) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: CricNationApp()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('phone-field')), '9876543210');
    await tester.tap(find.byKey(const Key('login-continue')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('otp-field')), '000000');
    await tester.tap(find.byKey(const Key('otp-verify')));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect OTP'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('otp-field')), '123456');
    await tester.tap(find.byKey(const Key('otp-verify')));
    await tester.pumpAndSettle();
    expect(find.text('Hi Ravi'), findsOneWidget);
    expect(find.byKey(const Key('next-booking-card')), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-book-ground')));
    await tester.pumpAndSettle();
    expect(find.text('Using your preferences'), findsOneWidget);
    expect(find.text('Greenfield Cricket Ground'), findsWidgets);

    await tester.tap(find.byKey(const Key('clear-preferences')));
    await tester.pumpAndSettle();
    expect(find.text('Using your preferences'), findsNothing);

    await tester.tap(find.text('Deccan Oval').last);
    await tester.pumpAndSettle();
    expect(find.text('Sessions and prices'), findsOneWidget);
    expect(find.byKey(const Key('book-a-session')), findsOneWidget);
  });
}
