import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:photo_calendar/main.dart';

void main() {
  testWidgets('Calendar home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.text('MM Calendar'), findsOneWidget);
    expect(find.textContaining('Myanmar Year'), findsOneWidget);
  });
}
