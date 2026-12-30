import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/custom_pair_form_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpHost(
    WidgetTester tester,
    AntoraController controller, {
    AntonymPair? existingPair,
    String? initialTopicId,
  }) async {
    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => CustomPairFormScreen.show(
                    context,
                    existingPair: existingPair,
                    initialTopicId: initialTopicId,
                  ),
                  child: const Text('Open Form'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open Form'));
    await tester.pumpAndSettle();
  }

  testWidgets('CustomPairFormScreen validates, adds, edits, and deletes custom pairs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    await pumpHost(tester, controller, initialTopicId: 'daily');

    final formScroll = find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    final addButton = find.descendant(
      of: find.byType(Form),
      matching: find.text('Add Custom Pair'),
    );

    // Rejects identical word and antonym
    await tester.enterText(find.widgetWithText(TextFormField, 'Word *'), 'calm');
    await tester.enterText(find.widgetWithText(TextFormField, 'Antonym *'), 'calm');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Simple Explanation *'),
      'Testing duplicate rejection.',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(formScroll, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.text('Must differ from word'), findsOneWidget);
    expect(controller.customPairs, isEmpty);

    // Accepts valid entry
    await tester.ensureVisible(find.widgetWithText(TextFormField, 'Antonym *'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Antonym *'), 'tense');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(formScroll, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(controller.customPairs.length, 1);
    final created = controller.customPairs.first;
    expect(created.word, 'calm');
    expect(created.antonym, 'tense');
    expect(controller.pairsForTopic('daily').map((p) => p.id), contains(created.id));
    expect(find.text('Open Form'), findsOneWidget);

    // Edit existing custom pair
    await pumpHost(tester, controller, existingPair: created);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Simple Explanation *'),
      'Updated explanation.',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(formScroll, const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(controller.pairById(created.id)?.simpleExplanation, 'Updated explanation.');

    // Delete existing custom pair
    await pumpHost(
      tester,
      controller,
      existingPair: controller.pairById(created.id),
    );
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(controller.customPairs, isEmpty);
  });
}
