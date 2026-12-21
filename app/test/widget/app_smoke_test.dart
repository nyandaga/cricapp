import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cricnation/app.dart';

void main() {
  testWidgets('app starts on the login screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CricNationApp()));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });
}
