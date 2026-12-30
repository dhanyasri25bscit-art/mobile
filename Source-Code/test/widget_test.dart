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
    await tester.scrollUntilVisible(find.text('Learned'), 200);
    expect(find.text('Learned'), findsOneWidget);
    expect(find.text('Bookmarked'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('See examples'), -200);
    await tester.tap(find.text('See examples'));
    await tester.pumpAndSettle();
    expect(find.text('Hide examples'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.category_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('Organized antonym resources by everyday theme'), findsOneWidget);
    expect(find.text('Daily Conversation'), findsOneWidget);
    expect(find.text('Emotions & Tone'), findsOneWidget);
    expect(find.text('Antonym Guide'), findsOneWidget);

    await tester.tap(find.text('Antonym Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Gradable Antonyms'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Complementary Antonyms'), 200);
    expect(find.text('Complementary Antonyms'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Relational Antonyms'), 200);
    expect(find.text('Relational Antonyms'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daily Conversation').first);
    await tester.pumpAndSettle();
    expect(find.text('Practice This Topic'), findsOneWidget);
    expect(find.text('Bookmarked'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.view_agenda_outlined));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1'), findsOneWidget);
    await tester.tap(find.text('Practice This Topic'));
    await tester.pumpAndSettle();
    expect(find.text('Filtered: Daily Conversation'), findsOneWidget);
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
