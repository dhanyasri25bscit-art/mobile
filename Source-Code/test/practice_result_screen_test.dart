import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/practice_result_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PracticeResultScreen displays score, newly mastered, missed review, and save action', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    final session = await controller.recordPracticeSession(
      mode: PracticeMode.contextQuiz,
      topicId: 'daily',
      practicedPairIds: const ['daily_01', 'daily_02', 'daily_03'],
      missedPairIds: const ['daily_02'],
    );

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: PracticeResultScreen(
            session: session,
            scopeLabel: 'Daily Conversation',
            newlyMasteredPairIds: const ['daily_01'],
          ),
        ),
      ),
    );

    expect(find.text('67%'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Newly Mastered (1)'), findsOneWidget);
    expect(find.text('Review Missed Pairs (1)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Save Missed to Reference'), 200);
    await tester.tap(find.text('Save Missed to Reference'));
    await tester.pumpAndSettle();

    expect(controller.progressFor('daily_02').isBookmarked, isTrue);
    expect(find.text('Saved to Reference'), findsOneWidget);
  });
}
