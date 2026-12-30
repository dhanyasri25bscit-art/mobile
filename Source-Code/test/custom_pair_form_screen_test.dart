import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/custom_pair_form_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CustomPairFormScreen validates, adds, edits, and deletes custom pairs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const CustomPairFormScreen(initialTopicId: 'daily'),
        ),
      ),
    );

    // Rejects identical word and antonym
    await tester.enterText(find.widgetWithText(TextFormField, 'Word *'), 'calm');
    await tester.enterText(find.widgetWithText(TextFormField, 'Antonym *'), 'calm');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Simple Explanation *'),
      'Testing duplicate rejection.',
    );
    await tester.scrollUntilVisible(
      find.text('Add Custom Pair').last,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add Custom Pair').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Must differ from word'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Must differ from word'), findsOneWidget);
    expect(controller.customPairs, isEmpty);

    // Accepts valid entry
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Antonym *'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Antonym *'), 'tense');
    await tester.scrollUntilVisible(
      find.text('Add Custom Pair').last,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add Custom Pair').last);
    await tester.pumpAndSettle();

    expect(controller.customPairs.length, 1);
    final created = controller.customPairs.first;
    expect(created.word, 'calm');
    expect(created.antonym, 'tense');
    expect(controller.pairsForTopic('daily').map((p) => p.id), contains(created.id));

    // Edit & Delete
    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: CustomPairFormScreen(existingPair: created),
        ),
      ),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Simple Explanation *'),
      'Updated explanation.',
    );
    await tester.scrollUntilVisible(
      find.text('Save Changes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(controller.pairById(created.id)?.simpleExplanation, 'Updated explanation.');

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: CustomPairFormScreen(existingPair: controller.pairById(created.id)),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(controller.customPairs, isEmpty);
  });
}
