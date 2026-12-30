import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/history_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('HistoryScreen renders 7-day chart, topic bars, and expandable missed pairs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final now = DateTime(2026, 12, 30, 14, 0);
    final controller = AntoraController(storage: storage, clock: () => now);
    await controller.load();

    await controller.recordPracticeSession(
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
          home: HistoryScreen(referenceDate: now),
        ),
      ),
    );

    expect(find.text('Last 7 Days'), findsOneWidget);
    expect(find.text('1 of 7 days active'), findsOneWidget);
    expect(find.text('Mastery by Topic'), findsOneWidget);
    expect(find.text('Daily Conversation'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Context Quiz'), 200);
    expect(find.text('2/3 (67%)'), findsOneWidget);

    await tester.tap(find.text('Context Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Missed pairs (1):'), findsOneWidget);
    expect(find.text('accept ↔ refuse'), findsOneWidget);
  });
}
