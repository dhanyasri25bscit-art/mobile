import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/reference_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ReferenceScreen switches between Saved, Custom, and Notes tabs with filters', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    await controller.toggleBookmark('daily_01');
    await controller.savePersonalNote('emotions_01', 'Use deep breaths cue');
    await controller.addCustomPair(
      const AntonymPair(
        id: 'custom_ref_1',
        word: 'crisp',
        antonym: 'soggy',
        partOfSpeech: PartOfSpeech.adjective,
        topicId: 'describing',
        difficulty: DifficultyLevel.intermediate,
        simpleExplanation: 'Crunchy vs. overly wet.',
        wordExample: 'Crisp toast for breakfast.',
        antonymExample: 'Soggy fries in steam.',
      ),
    );

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: ReferenceScreen()),
        ),
      ),
    );

    // Saved tab shows bookmarked pair
    expect(find.text('Saved (1)'), findsOneWidget);
    expect(find.text('Agree'), findsOneWidget);

    // Custom tab shows custom pair
    await tester.tap(find.text('Custom (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Crisp'), findsOneWidget);

    // Notes tab shows noted pair
    await tester.tap(find.text('Notes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Calm'), findsOneWidget);
    expect(find.text('Use deep breaths cue'), findsOneWidget);

    // Quick search filters out non-matching entry
    await tester.enterText(find.byType(TextField), 'no-match-xyz');
    await tester.pumpAndSettle();
    expect(find.text('No matching reference entries'), findsOneWidget);
  });
}
