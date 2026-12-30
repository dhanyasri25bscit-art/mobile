import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
    expect(find.text('Topics'), findsWidgets);
    expect(find.text('Practice'), findsWidgets);
    expect(find.text('Reference'), findsWidgets);
    expect(find.text('Daily Goal'), findsOneWidget);
    expect(find.text('Learned'), findsOneWidget);
    expect(find.text('Bookmarked'), findsOneWidget);

    await tester.tap(find.text('See examples'));
    await tester.pumpAndSettle();
    expect(find.text('Hide examples'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.category_outlined).last);
    await tester.pump();
    expect(find.text('Organized antonym resources by everyday theme'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.quiz_outlined).last);
    await tester.pump();
    expect(find.text('Interactive exercises to strengthen everyday recall'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bookmarks_outlined).last);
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
