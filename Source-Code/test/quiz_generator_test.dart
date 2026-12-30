import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/data/antora_seed_data.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/quiz_screen.dart';
import 'package:antora/services/quiz_generator.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('QuizGenerator produces both question types with unique valid options', () {
    final generator = QuizGenerator(random: Random(42));
    final targets = AntoraSeedData.pairsForTopic('daily').take(6).toList();
    final questions = generator.generateQuestions(
      targetPairs: targets,
      poolPairs: AntoraSeedData.pairs,
    );

    expect(questions.length, 6);
    expect(
      questions.any((q) => q.type == QuizQuestionType.oppositeChoice),
      isTrue,
    );
    expect(
      questions.any((q) => q.type == QuizQuestionType.contextFillBlank),
      isTrue,
    );

    for (final q in questions) {
      expect(q.options.length, 4);
      expect(q.options.toSet().length, 4);
      expect(q.options, contains(q.correctAnswer));
      expect(q.hint, isNotEmpty);
      if (q.type == QuizQuestionType.contextFillBlank) {
        expect(q.sentenceWithBlank, contains('________'));
      }
    }
  });

  testWidgets('QuizScreen supports hint, feedback, next step, and session recording', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    final targets = controller.pairsForTopic('daily').take(2).toList();
    final questions = QuizGenerator(random: Random(7)).generateQuestions(
      targetPairs: targets,
      poolPairs: controller.allPairs,
    );

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: QuizScreen(
            pairs: targets,
            scopeLabel: 'Daily Conversation',
            topicId: 'daily',
            questionsOverride: questions,
          ),
        ),
      ),
    );

    expect(find.text('Step 1 of 2'), findsOneWidget);
    await tester.tap(find.text('Show Hint'));
    await tester.pumpAndSettle();
    expect(find.text(questions.first.hint), findsOneWidget);

    await tester.scrollUntilVisible(find.text(questions.first.correctAnswer), 200);
    await tester.tap(find.text(questions.first.correctAnswer));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Correct!'), 200);
    expect(find.text('Correct!'), findsOneWidget);

    await tester.tap(find.text('Next Step'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 2'), findsOneWidget);

    await tester.scrollUntilVisible(find.text(questions.last.correctAnswer), 200);
    await tester.tap(find.text(questions.last.correctAnswer));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish Session'));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('2/2'), findsOneWidget);
    expect(find.text('Back to Practice'), findsOneWidget);
    expect(controller.practiceHistory.length, 1);
    expect(controller.practiceHistory.first.score, 2);
  });
}
