import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/app.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  testWidgets('Antora app shell renders navigation tabs and switches views', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AntoraApp());
    await tester.pumpAndSettle();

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

  test('AppTheme provides distinct polarity tokens for light and dark themes', () {
    final lightPolarity = AppTheme.light.extension<PolarityColors>();
    final darkPolarity = AppTheme.dark.extension<PolarityColors>();

    expect(lightPolarity, isNotNull);
    expect(darkPolarity, isNotNull);
    expect(lightPolarity!.wordAccent, isNot(equals(lightPolarity.antonymAccent)));
    expect(darkPolarity!.wordAccent, isNot(equals(darkPolarity.antonymAccent)));
    expect(lightPolarity.wordContainer, isNot(equals(darkPolarity.wordContainer)));
  });
}
