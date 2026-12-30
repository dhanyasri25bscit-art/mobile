import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/match_game_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MatchGameScreen handles mismatches, matches, explanation, and replay', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    final pairs = controller.pairsForTopic('daily').take(2).toList();
    final first = pairs[0];
    final second = pairs[1];

    String cap(String s) => s[0].toUpperCase() + s.substring(1);

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: MatchGameScreen(
            pairs: pairs,
            scopeLabel: 'Daily Conversation',
            topicId: 'daily',
            shuffleTiles: false,
          ),
        ),
      ),
    );

    // Mismatch first
    await tester.tap(find.text(cap(first.word)));
    await tester.pump();
    await tester.tap(find.text(cap(second.antonym)));
    await tester.pumpAndSettle();
    expect(find.text('1 move'), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);

    // Match first pair
    await tester.tap(find.text(cap(first.word)));
    await tester.pump();
    await tester.tap(find.text(cap(first.antonym)));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text(first.simpleExplanation), findsOneWidget);

    // Match second pair -> PracticeResultScreen
    await tester.tap(find.text(cap(second.word)));
    await tester.pump();
    await tester.tap(find.text(cap(second.antonym)));
    await tester.pumpAndSettle();
    expect(find.text('Session Results'), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);
    expect(controller.practiceHistory.length, 1);

    // Retry Missed launches MatchGameScreen again
    await tester.scrollUntilVisible(find.text('Retry Missed'), 200);
    await tester.tap(find.text('Retry Missed'));
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);
    expect(find.text('0 moves'), findsOneWidget);
  });
}
