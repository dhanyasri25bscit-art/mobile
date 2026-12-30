import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/practice_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PracticeScreen lets user select mode, scope, length and shows summary', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();
    await controller.recordPracticeSession(
      mode: PracticeMode.contextQuiz,
      topicId: 'daily',
      practicedPairIds: const ['daily_01', 'daily_02'],
      missedPairIds: const ['daily_02'],
    );

    PracticeLaunchConfig? launched;

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: PracticeScreen(
              onStartSession: (config) => launched = config,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Match Opposites'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('5 pairs'), 200);
    await tester.tap(find.text('5 pairs'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Start Match Opposites (5 pairs)'), 200);
    await tester.tap(find.text('Start Match Opposites (5 pairs)'));
    await tester.pumpAndSettle();

    expect(launched, isNotNull);
    expect(launched!.mode, PracticeMode.matchOpposites);
    expect(launched!.pairs.length, 5);

    await tester.scrollUntilVisible(find.text('Avg Accuracy'), 200);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
  });
}
