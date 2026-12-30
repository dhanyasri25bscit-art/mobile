import 'package:flutter_test/flutter_test.dart';

import 'package:antora/app.dart';

void main() {
  testWidgets('Antora app shell renders navigation tabs and switches views', (tester) async {
    await tester.pumpWidget(const AntoraApp());

    expect(find.text('Antora'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Topics'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Reference'), findsOneWidget);

    await tester.tap(find.text('Topics'));
    await tester.pump();
    expect(find.text('Organized antonym resources by everyday theme'), findsOneWidget);

    await tester.tap(find.text('Practice'));
    await tester.pump();
    expect(find.text('Interactive exercises to strengthen everyday recall'), findsOneWidget);

    await tester.tap(find.text('Reference'));
    await tester.pump();
    expect(find.text('Your reusable personal antonym library'), findsOneWidget);
  });
}
