import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:antora/screens/guide_screen.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  testWidgets('GuideScreen displays interactive antonym types, all 6 prefixes, and tips', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const GuideScreen(),
      ),
    );

    expect(find.text('Gradable Antonyms'), findsOneWidget);
    expect(find.text('hot ↔ cold'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Complementary Antonyms'), 200);
    expect(find.text('Complementary Antonyms'), findsOneWidget);
    expect(find.text('open ↔ closed'), findsOneWidget);

    // Expand Complementary card to reveal tip
    await tester.tap(find.text('Complementary Antonyms'));
    await tester.pumpAndSettle();
    expect(
      find.text('Avoid "very" with complementary pairs (say "completely closed", not "very closed").'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(find.text('Relational Antonyms'), 200);
    expect(find.text('Relational Antonyms'), findsOneWidget);
    expect(find.text('buy ↔ sell'), findsOneWidget);

    // Verify all 6 prefixes are reachable
    for (final prefix in ['un-', 'in-', 'im-', 'dis-', 'il-', 'ir-']) {
      if (find.text(prefix).evaluate().isEmpty) {
        await tester.scrollUntilVisible(find.text(prefix), 100);
      }
      expect(find.text(prefix), findsOneWidget, reason: 'Missing prefix $prefix');
    }

    // Verify Everyday Communication Tips section
    if (find.text('Everyday Communication Tips').evaluate().isEmpty) {
      await tester.scrollUntilVisible(find.text('Everyday Communication Tips'), 100);
    }
    expect(find.text('Everyday Communication Tips'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Soften blunt contrasts'), 100);
    expect(find.text('Soften blunt contrasts'), findsOneWidget);
  });
}
