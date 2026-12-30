import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/flashcard_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('FlashcardScreen flips card and updates mastery immediately', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    final pairs = controller.pairsForTopic('daily').take(2).toList();

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: FlashcardScreen(
            pairs: pairs,
            scopeLabel: 'Daily Conversation',
            topicId: 'daily',
          ),
        ),
      ),
    );

    expect(find.text('Card 1 of 2'), findsOneWidget);
    expect(find.text('Tap card to reveal its opposite'), findsOneWidget);

    await tester.tap(find.text('Flip to Reveal Antonym'));
    await tester.pumpAndSettle();
    expect(find.text('ANSWER & VISUALIZATION'), findsOneWidget);
    expect(find.text(pairs[0].simpleExplanation), findsOneWidget);

    await tester.tap(find.text('Still Learning'));
    await tester.pumpAndSettle();
    expect(controller.progressFor(pairs[0].id).masteryLevel, MasteryLevel.learning);
    expect(find.text('Card 2 of 2'), findsOneWidget);

    await tester.tap(find.text('Got It'));
    await tester.pumpAndSettle();
    expect(find.text('Session Results'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('Review Missed Pairs (1)'), findsOneWidget);
    expect(controller.practiceHistory.length, 1);
  });
}
